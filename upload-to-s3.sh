#!/bin/bash

# Upload Next.js build files to OVHcloud S3
# This script avoids using ListObjectsV2 which is not supported by OVHcloud

BUCKET="my-static-site"
SOURCE_DIR="nextjs-app/out"
PROFILE="ovhcloud"

echo "Uploading files from $SOURCE_DIR to s3://$BUCKET/"

# Function to upload a file
upload_file() {
    local file_path="$1"
    local s3_key="${file_path#$SOURCE_DIR/}"
    
    echo "Uploading: $s3_key"
    aws s3 cp "$file_path" "s3://$BUCKET/$s3_key" --profile "$PROFILE"
}

# Find all files in the source directory and upload them
find "$SOURCE_DIR" -type f | while read -r file; do
    upload_file "$file"
done

echo "Upload complete!" 
