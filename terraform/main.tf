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

resource "ovh_cloud_project_container" "bucket" {
  service_name   = data.ovh_cloud_project.project.service_name
  name           = var.bucket_name
  region         = var.region
  container_type = "public"
}

output "bucket_url" {
  value = "https://${ovh_cloud_project_container.bucket.name}.s3.${var.region}.io.cloud.ovh.net"
}

output "s3_access_key" {
  value     = ovh_cloud_project_user_s3_credential.s3_creds.access
  sensitive = true
}

output "s3_secret_key" {
  value     = ovh_cloud_project_user_s3_credential.s3_creds.secret
  sensitive = true
} 