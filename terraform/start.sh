#!/bin/bash

# Start script for OVHcloud hobby infrastructure
# This script creates the infrastructure and provides connection info

set -e

echo "🚀 Starting OVHcloud hobby infrastructure..."

# Check if variables file exists
if [ ! -f "variables.tfvars" ]; then
    echo "❌ Error: variables.tfvars file not found!"
    echo "Please copy variables.tfvars.example to variables.tfvars and fill in your values."
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Error: Terraform is not installed!"
    echo "Please install Terraform first: https://www.terraform.io/downloads.html"
    exit 1
fi

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init

# Plan the deployment
echo "📋 Planning deployment..."
terraform plan -var-file="variables.tfvars"

# Ask for confirmation
read -p "Do you want to proceed with the deployment? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Deployment cancelled."
    exit 1
fi

# Apply the configuration
echo "🔨 Creating infrastructure..."
terraform apply -var-file="variables.tfvars" -auto-approve

# Get the server IP
SERVER_IP=$(terraform output -raw server_ip)

echo ""
echo "✅ Infrastructure created successfully!"
echo ""
echo "🌐 Server Information:"
echo "   IP Address: $SERVER_IP"
echo "   SSH Command: ssh ubuntu@$SERVER_IP"
echo ""
echo "📝 Next Steps:"
echo "   1. Wait 2-3 minutes for the server to finish bootstrapping"
echo "   2. SSH to the server: ssh ubuntu@$SERVER_IP"
echo "   3. Clone your Next.js app to /opt/hobby-app"
echo "   4. Run the deployment script: ./deploy.sh"
echo ""
echo "💡 Useful Commands:"
echo "   - View server status: terraform show"
echo "   - Destroy infrastructure: ./stop.sh"
echo "   - View logs: ssh ubuntu@$SERVER_IP 'pm2 logs'"
echo ""
echo "🔒 Security Note:"
echo "   The server is configured with UFW firewall and only allows SSH, HTTP, and HTTPS."
echo "   Consider setting up SSL with Let's Encrypt once you have a domain." 