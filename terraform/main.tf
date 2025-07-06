terraform {
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = ">= 0.34"
    }
  }
}

provider "ovh" {
  endpoint           = "ovh-eu"
  application_key    = var.application_key
  application_secret = var.application_secret
  consumer_key       = var.consumer_key
}

variable "application_key" {}
variable "application_secret" {}
variable "consumer_key" {}
variable "project_id" {}
variable "bucket_name" {}
variable "region" {}
variable "cdn_cache_rules" {
  description = "Cache rules for the CDN (optional)"
  type        = list(map(string))
  default     = []
}

# Use your existing Public Cloud project ID
# You can find it in the OVHcloud Control Panel

data "ovh_cloud_project" "project" {
  service_name = var.project_id
}

resource "ovh_cloud_project_user" "s3_user" {
  service_name = data.ovh_cloud_project.project.service_name
  description  = "S3 user for static site deploy"
}

resource "ovh_cloud_project_user_s3_credential" "s3_creds" {
  service_name = data.ovh_cloud_project.project.service_name
  user_id      = ovh_cloud_project_user.s3_user.id
}

resource "ovh_cloud_project_storage" "bucket" {
  service_name = var.project_id
  region_name  = var.region
  name         = var.bucket_name
}

# CDN Configuration
resource "ovh_cloud_project_cdn" "cdn" {
  service_name = data.ovh_cloud_project.project.service_name
  description  = "CDN for static site"
  
  # Point to the S3 bucket
  origin {
    type = "object-storage"
    url  = "https://${var.bucket_name}.s3.${var.region}.io.cloud.ovh.net"
  }

  # Dynamic cache rules
  dynamic "cache_rules" {
    for_each = var.cdn_cache_rules
    content {
      pattern = cache_rules.value.pattern
      ttl     = cache_rules.value.ttl
    }
  }
}

output "bucket_url" {
  value = "https://${var.bucket_name}.s3.${var.region}.io.cloud.ovh.net"
}

output "cdn_url" {
  value = ovh_cloud_project_cdn.cdn.url
}

output "s3_access_key" {
  value     = ovh_cloud_project_user_s3_credential.s3_creds.access_key_id
  sensitive = true
}

output "s3_secret_key" {
  value     = ovh_cloud_project_user_s3_credential.s3_creds.secret_access_key
  sensitive = true
} 