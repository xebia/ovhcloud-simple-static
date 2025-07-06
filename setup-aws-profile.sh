#!/bin/bash

# Setup AWS CLI profile for OVHcloud S3 using Terraform outputs
# This script fetches credentials from Terraform and configures AWS CLI

set -e  # Exit on any error

echo "🔧 Setting up AWS CLI profile for OVHcloud S3..."

# Check if we're in the right directory
if [ ! -d "terraform" ]; then
    echo "❌ Error: terraform directory not found. Run this script from the project root."
    exit 1
fi

# Check if Terraform outputs exist
if [ ! -f "terraform/terraform.tfstate" ]; then
    echo "❌ Error: Terraform state not found. Run 'terraform apply' first."
    exit 1
fi

# Get credentials from Terraform outputs
echo "📡 Fetching credentials from Terraform outputs..."

cd terraform

# Get the credentials (using -raw to avoid quotes)
ACCESS_KEY=$(terraform output -raw s3_access_key)
SECRET_KEY=$(terraform output -raw s3_secret_key)

# Get the bucket config
BUCKET_NAME=$(grep '^bucket_name' variables.tfvars | cut -d'=' -f2 | tr -d ' "')
REGION=$(grep '^region' variables.tfvars | cut -d'=' -f2 | tr -d ' "' | tr '[:upper:]' '[:lower:]')

cd ..

echo "✅ Credentials retrieved successfully"
echo ""
echo "   Set bucket name: $BUCKET_NAME"
echo "   Set region: $REGION"
echo ""

# Configure AWS CLI profile
echo "⚙️  Configuring AWS CLI profile 'ovhcloud'..."

aws configure set aws_access_key_id "$ACCESS_KEY" --profile ovhcloud
aws configure set aws_secret_access_key "$SECRET_KEY" --profile ovhcloud
aws configure set region "$REGION" --profile ovhcloud
aws configure set endpoint_url "https://s3.$(echo $REGION | tr '[:lower:]' '[:upper:]').io.cloud.ovh.net" --profile ovhcloud

# Test the configuration
echo "🧪 Testing AWS CLI configuration..."

if aws s3 ls s3://$BUCKET_NAME --profile ovhcloud >/dev/null 2>&1; then
    echo "✅ AWS CLI profile configured successfully!"
    echo ""
    echo "   Profile: ovhcloud"
    echo "   Bucket: s3://$BUCKET_NAME"
    echo ""
    echo "🚀 You can now run: ./upload-to-s3.sh"
else
    echo "⚠️  AWS CLI profile configured, but bucket access test failed."
    echo "   This might be due to bucket permissions or ACL settings."
    echo "   You can still try running: ./upload-to-s3.sh"
fi

echo ""
echo "📋 Profile configuration:"
aws configure list --profile ovhcloud
