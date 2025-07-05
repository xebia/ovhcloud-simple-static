#!/bin/bash

# Cloud-init script for Next.js hobby app server
# This script runs on first boot to set up the server

set -e

# Update system
echo "Updating system packages..."
apt-get update
apt-get upgrade -y

# Install essential packages
echo "Installing essential packages..."
apt-get install -y \
    curl \
    wget \
    git \
    unzip \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    ufw \
    certbot \
    python3-certbot-nginx

# Install Node.js 18.x
echo "Installing Node.js..."
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs

# Install Docker
echo "Installing Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Add ubuntu user to docker group
usermod -aG docker ubuntu

# Install PM2 globally
echo "Installing PM2..."
npm install -g pm2

# Install NGINX
echo "Installing NGINX..."
apt-get install -y nginx

# Configure firewall
echo "Configuring firewall..."
ufw --force enable
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 'Nginx Full'
ufw allow 3000  # Next.js app port

# Create application directory
echo "Creating application directory..."
mkdir -p /opt/hobby-app
chown ubuntu:ubuntu /opt/hobby-app

# Create NGINX configuration
echo "Configuring NGINX..."
cat > /etc/nginx/sites-available/hobby-app << 'EOF'
server {
    listen 80;
    server_name ${domain_name} _;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
    add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_proxied expired no-cache no-store private must-revalidate auth;
    gzip_types text/plain text/css text/xml text/javascript application/x-javascript application/xml+rss application/javascript;

    # Static files (for static export)
    location / {
        root /opt/hobby-app/out;
        try_files $uri $uri/ /index.html;
        
        # Cache static assets
        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }

    # API routes (for Next.js API or separate backend)
    location /api/ {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Health check endpoint
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }
}
EOF

# Enable the site
ln -sf /etc/nginx/sites-available/hobby-app /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Test NGINX configuration
nginx -t

# Create PM2 ecosystem file
echo "Creating PM2 configuration..."
cat > /opt/hobby-app/ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: 'hobby-app',
    script: 'npm',
    args: 'start',
    cwd: '/opt/hobby-app',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '1G',
    env: {
      NODE_ENV: 'production',
      PORT: 3000
    },
    env_production: {
      NODE_ENV: 'production',
      PORT: 3000
    }
  }]
};
EOF

# Create deployment script
echo "Creating deployment script..."
cat > /opt/hobby-app/deploy.sh << 'EOF'
#!/bin/bash
set -e

echo "Starting deployment..."

# Pull latest changes
git pull origin main

# Install dependencies
npm ci --only=production

# Build the application
npm run build

# Export static files (if using static export)
if [ -f "next.config.js" ] && grep -q "output: 'export'" next.config.js; then
    npm run export
fi

# Restart PM2
pm2 restart ecosystem.config.js --env production

echo "Deployment completed successfully!"
EOF

chmod +x /opt/hobby-app/deploy.sh

# Create a simple health check script
echo "Creating health check script..."
cat > /opt/hobby-app/health-check.sh << 'EOF'
#!/bin/bash
# Simple health check script
if curl -f http://localhost:3000/health > /dev/null 2>&1; then
    echo "Application is healthy"
    exit 0
else
    echo "Application is not responding"
    exit 1
fi
EOF

chmod +x /opt/hobby-app/health-check.sh

# Set up log rotation
echo "Setting up log rotation..."
cat > /etc/logrotate.d/hobby-app << 'EOF'
/opt/hobby-app/.pm2/logs/*.log {
    daily
    missingok
    rotate 7
    compress
    delaycompress
    notifempty
    create 644 ubuntu ubuntu
}
EOF

# Create a systemd service for PM2
echo "Setting up PM2 systemd service..."
pm2 startup systemd -u ubuntu --hp /home/ubuntu

# Set proper permissions
chown -R ubuntu:ubuntu /opt/hobby-app

# Restart NGINX
systemctl restart nginx
systemctl enable nginx

# Create a welcome message
cat > /opt/hobby-app/README.md << 'EOF'
# Hobby App Server

This server has been automatically configured with:

- Node.js 18.x
- PM2 (Process Manager)
- NGINX (Reverse Proxy)
- Docker
- UFW Firewall
- Certbot (for SSL)

## Quick Start

1. Clone your Next.js app to `/opt/hobby-app`
2. Run `npm install`
3. Run `npm run build`
4. Run `pm2 start ecosystem.config.js`

## Useful Commands

- View logs: `pm2 logs`
- Restart app: `pm2 restart hobby-app`
- Stop app: `pm2 stop hobby-app`
- Deploy: `./deploy.sh`

## SSL Certificate

To get SSL certificate:
```bash
sudo certbot --nginx -d yourdomain.com
```

## Backup

Before destroying the server, backup your data:
```bash
# Backup app data
tar -czf app-backup-$(date +%Y%m%d).tar.gz /opt/hobby-app

# Backup database (if using local DB)
sudo -u postgres pg_dump yourdb > db-backup-$(date +%Y%m%d).sql
```
EOF

echo "Server setup completed successfully!"
echo "You can now SSH to the server and deploy your Next.js application." 