#!/bin/bash

# Stop script for OVHcloud hobby infrastructure
# This script safely destroys the infrastructure and backs up data

set -e

echo "🛑 Stopping OVHcloud hobby infrastructure..."

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Error: Terraform is not installed!"
    exit 1
fi

# Check if infrastructure exists
if [ ! -f ".terraform/terraform.tfstate" ]; then
    echo "❌ Error: No Terraform state found. Infrastructure may not exist."
    exit 1
fi

# Get server IP if available
SERVER_IP=$(terraform output -raw server_ip 2>/dev/null || echo "")

if [ ! -z "$SERVER_IP" ]; then
    echo "📦 Creating backup before destruction..."
    
    # Create backup directory
    BACKUP_DIR="backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # Try to backup application data
    echo "   Backing up application data..."
    if ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no ubuntu@$SERVER_IP "sudo tar -czf /tmp/app-backup.tar.gz /opt/hobby-app 2>/dev/null" 2>/dev/null; then
        scp -o ConnectTimeout=10 -o StrictHostKeyChecking=no ubuntu@$SERVER_IP:/tmp/app-backup.tar.gz "$BACKUP_DIR/" 2>/dev/null || echo "   Warning: Could not download app backup"
    else
        echo "   Warning: Could not create app backup (server may be down)"
    fi
    
    # Try to backup PM2 logs
    echo "   Backing up PM2 logs..."
    if ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no ubuntu@$SERVER_IP "sudo tar -czf /tmp/pm2-logs.tar.gz /opt/hobby-app/.pm2/logs 2>/dev/null" 2>/dev/null; then
        scp -o ConnectTimeout=10 -o StrictHostKeyChecking=no ubuntu@$SERVER_IP:/tmp/pm2-logs.tar.gz "$BACKUP_DIR/" 2>/dev/null || echo "   Warning: Could not download PM2 logs backup"
    fi
    
    echo "   Backup saved to: $BACKUP_DIR/"
fi

# Ask for confirmation
echo ""
echo "⚠️  This will destroy all infrastructure including:"
echo "   - Server instance"
echo "   - Floating IP"
echo "   - Security groups"
echo "   - Object storage container"
echo ""
read -p "Are you sure you want to proceed? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Destruction cancelled."
    exit 1
fi

# Destroy the infrastructure
echo "🗑️  Destroying infrastructure..."
terraform destroy -auto-approve

echo ""
echo "✅ Infrastructure destroyed successfully!"
echo ""
if [ ! -z "$BACKUP_DIR" ]; then
    echo "📦 Backup files are available in: $BACKUP_DIR/"
    echo "   You can restore your application data from these backups."
fi
echo ""
echo "💡 To recreate the infrastructure, run: ./start.sh" 