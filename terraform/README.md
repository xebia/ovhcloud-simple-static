# OVHcloud Hobby Infrastructure

This Terraform configuration creates a cost-effective infrastructure for hosting Next.js hobby projects on OVHcloud. It's designed to be easily started and stopped to minimize costs when not in use.

## 🏗️ Infrastructure Overview

This setup creates:

- **OVH Public Cloud Instance** (Ubuntu 22.04, 2 vCPUs, 2GB RAM, 20GB SSD)
- **Floating IP** for consistent access
- **Security Groups** with proper firewall rules
- **Object Storage Container** for static assets
- **Automated server bootstrap** with Node.js, Docker, PM2, and NGINX

## 💰 Cost Optimization

- Uses **OVH Public Cloud Instances** (not traditional VPS) - can be stopped to save costs
- Small instance size (`d1-2`) - ~€5-10/month when running
- Easy destroy/recreate with Terraform
- Automatic backups before destruction

## 🚀 Quick Start

### Prerequisites

1. **OVH Account** with Public Cloud access
2. **Terraform** installed (v1.0+)
3. **SSH Key Pair** for server access
4. **OVH API Credentials**

### 1. Get OVH API Credentials

1. Go to [OVH API Token Creation](https://api.ovh.com/createToken/)
2. Create a token with these rights:
   - `GET /cloud/project/*`
   - `POST /cloud/project/*`
   - `PUT /cloud/project/*`
   - `DELETE /cloud/project/*`
3. Note down: Application Key, Application Secret, Consumer Key

### 2. Get Your Project ID

1. Go to OVH Control Panel → Public Cloud
2. Copy your Project ID (found in the URL or project settings)

### 3. Setup Configuration

```bash
cd terraform
cp variables.tfvars.example variables.tfvars
```

Edit `variables.tfvars` with your values:

```hcl
ovh_application_key    = "your_application_key"
ovh_application_secret = "your_application_secret"
ovh_consumer_key       = "your_consumer_key"
project_id             = "your_project_id"
ssh_public_key         = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC..."
domain_name            = "yourdomain.com"  # Optional
```

### 4. Deploy Infrastructure

```bash
chmod +x start.sh stop.sh
./start.sh
```

### 5. Deploy Your Next.js App

```bash
# SSH to your server
ssh ubuntu@YOUR_SERVER_IP

# Clone your Next.js app
cd /opt/hobby-app
git clone https://github.com/yourusername/your-nextjs-app .

# Install dependencies and build
npm install
npm run build

# Start the application
pm2 start ecosystem.config.js
```

## 📁 File Structure

```
terraform/
├── main.tf                 # Main Terraform configuration
├── cloud-init.sh          # Server bootstrap script
├── variables.tfvars.example # Example variables file
├── start.sh               # Infrastructure creation script
├── stop.sh                # Infrastructure destruction script
└── README.md              # This file
```

## 🔧 Configuration Options

### Instance Size

Edit `main.tf` to change the instance size:

```hcl
flavor_id = "d1-2"  # Current: 2 vCPUs, 2GB RAM, 20GB SSD
```

Available sizes:

- `d1-1`: 1 vCPU, 1GB RAM, 10GB SSD (~€3-5/month)
- `d1-2`: 2 vCPUs, 2GB RAM, 20GB SSD (~€5-10/month)
- `d1-4`: 4 vCPUs, 4GB RAM, 40GB SSD (~€10-20/month)

### Region

Change the region in `main.tf`:

```hcl
name = "GRA9"  # Gravelines, France
```

Available regions:

- `GRA9`: Gravelines, France
- `SBG9`: Strasbourg, France
- `BHS9`: Beauharnois, Canada
- `WAW9`: Warsaw, Poland

## 🛠️ Server Features

The server is automatically configured with:

- **Node.js 18.x** for running Next.js applications
- **PM2** for process management and auto-restart
- **NGINX** as reverse proxy with optimized configuration
- **Docker** for containerized applications
- **UFW Firewall** with secure defaults
- **Certbot** for SSL certificates
- **Log rotation** for PM2 logs
- **Health check endpoint** at `/health`

## 📊 Monitoring & Logs

```bash
# View application logs
ssh ubuntu@YOUR_SERVER_IP 'pm2 logs'

# View NGINX logs
ssh ubuntu@YOUR_SERVER_IP 'sudo tail -f /var/log/nginx/access.log'

# Check application status
ssh ubuntu@YOUR_SERVER_IP 'pm2 status'

# Health check
curl http://YOUR_SERVER_IP/health
```

## 🔒 Security

- **UFW Firewall** enabled with only necessary ports open
- **SSH Key-based authentication** only
- **Security headers** configured in NGINX
- **Automatic security updates** enabled

## 🚀 Deployment Options

### Option 1: Manual Deployment

```bash
ssh ubuntu@YOUR_SERVER_IP
cd /opt/hobby-app
git pull
npm install
npm run build
pm2 restart ecosystem.config.js
```

### Option 2: Automated Deployment Script

```bash
ssh ubuntu@YOUR_SERVER_IP
cd /opt/hobby-app
./deploy.sh
```

### Option 3: GitHub Actions (Recommended)

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to OVHcloud
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Deploy via SSH
        uses: appleboy/ssh-action@v0.1.5
        with:
          host: ${{ secrets.SERVER_IP }}
          username: ubuntu
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /opt/hobby-app
            git pull origin main
            npm ci --only=production
            npm run build
            pm2 restart ecosystem.config.js
```

## 💾 Backup & Recovery

### Before Destroying Infrastructure

```bash
./stop.sh  # This automatically creates backups
```

### Manual Backup

```bash
ssh ubuntu@YOUR_SERVER_IP
sudo tar -czf /tmp/app-backup.tar.gz /opt/hobby-app
scp ubuntu@YOUR_SERVER_IP:/tmp/app-backup.tar.gz ./
```

### Restore from Backup

```bash
# After recreating infrastructure
scp app-backup.tar.gz ubuntu@YOUR_SERVER_IP:/tmp/
ssh ubuntu@YOUR_SERVER_IP
sudo tar -xzf /tmp/app-backup.tar.gz -C /
cd /opt/hobby-app
pm2 start ecosystem.config.js
```

## 🔧 Troubleshooting

### Common Issues

1. **SSH Connection Failed**

   - Wait 2-3 minutes for server bootstrap to complete
   - Check if your SSH key is correct
   - Verify firewall allows SSH (port 22)

2. **Application Not Starting**

   - Check PM2 logs: `pm2 logs`
   - Verify Node.js installation: `node --version`
   - Check application directory: `ls -la /opt/hobby-app`

3. **NGINX Not Serving**
   - Check NGINX status: `sudo systemctl status nginx`
   - Check NGINX config: `sudo nginx -t`
   - View NGINX logs: `sudo tail -f /var/log/nginx/error.log`

### Useful Commands

```bash
# Restart services
ssh ubuntu@YOUR_SERVER_IP 'sudo systemctl restart nginx'
ssh ubuntu@YOUR_SERVER_IP 'pm2 restart all'

# Check disk space
ssh ubuntu@YOUR_SERVER_IP 'df -h'

# Check memory usage
ssh ubuntu@YOUR_SERVER_IP 'free -h'

# View system logs
ssh ubuntu@YOUR_SERVER_IP 'sudo journalctl -f'
```

## 🎯 Next Steps

Once your basic infrastructure is running, consider:

1. **Add SSL Certificate**:

   ```bash
   ssh ubuntu@YOUR_SERVER_IP
   sudo certbot --nginx -d yourdomain.com
   ```

2. **Add Database** (PostgreSQL):

   ```bash
   ssh ubuntu@YOUR_SERVER_IP
   sudo apt-get install postgresql postgresql-contrib
   sudo -u postgres createuser ubuntu
   sudo -u postgres createdb hobby_app
   ```

3. **Setup Monitoring**:

   - Install Netdata: `bash <(curl -Ss https://my-netdata.io/kickstart.sh)`
   - Setup UptimeRobot for uptime monitoring

4. **Add CI/CD Pipeline**:
   - GitHub Actions for automated deployment
   - Docker containerization
   - Automated testing

## 📚 Resources

- [OVH Public Cloud Documentation](https://docs.ovh.com/gb/en/public-cloud/)
- [OVH Terraform Provider](https://registry.terraform.io/providers/ovh/ovh/latest)
- [Next.js Deployment Guide](https://nextjs.org/docs/deployment)
- [PM2 Documentation](https://pm2.keymetrics.io/docs/)

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
