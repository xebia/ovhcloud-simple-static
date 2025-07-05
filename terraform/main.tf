terraform {
  required_version = ">= 1.0"
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 0.34"
    }
  }
}

# OVH Provider Configuration
provider "ovh" {
  endpoint = "ovh-eu"  # Change to your region if needed
  # Credentials will be loaded from environment variables or variables file
}

# Variables
variable "ovh_application_key" {
  description = "OVH Application Key"
  type        = string
  sensitive   = true
}

variable "ovh_application_secret" {
  description = "OVH Application Secret"
  type        = string
  sensitive   = true
}

variable "ovh_consumer_key" {
  description = "OVH Consumer Key"
  type        = string
  sensitive   = true
}

variable "project_id" {
  description = "OVH Public Cloud Project ID"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH Public Key for server access"
  type        = string
}

variable "domain_name" {
  description = "Domain name for your application"
  type        = string
  default     = ""
}

# Data sources
data "ovh_cloud_project" "project" {
  service_name = var.project_id
}

data "ovh_cloud_project_region" "region" {
  service_name = data.ovh_cloud_project.project.service_name
  name         = "GRA9"  # Gravelines, France - change as needed
}

# SSH Key
resource "ovh_cloud_project_ssh_key" "ssh_key" {
  service_name = data.ovh_cloud_project.project.service_name
  name         = "hobby-project-key"
  public_key   = var.ssh_public_key
}

# Public Cloud Instance (cost-effective, can be stopped)
resource "ovh_cloud_project_instance" "app_server" {
  service_name = data.ovh_cloud_project.project.service_name
  name         = "nextjs-hobby-app"
  region       = data.ovh_cloud_project_region.region.name
  flavor_id    = "d1-2"  # Small instance: 2 vCPUs, 2GB RAM, 20GB SSD
  image_id     = "ubuntu-22.04"
  ssh_key_id   = ovh_cloud_project_ssh_key.ssh_key.id

  # Cloud-init script to bootstrap the server
  user_data = base64encode(templatefile("${path.module}/cloud-init.sh", {
    domain_name = var.domain_name
  }))

  tags = {
    project = "hobby"
    purpose = "nextjs-app"
  }
}

# Floating IP for the instance
resource "ovh_cloud_project_floatingip" "floating_ip" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  description  = "Floating IP for hobby app server"
}

# Attach floating IP to instance
resource "ovh_cloud_project_floatingip_attach" "attach_ip" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  floating_id  = ovh_cloud_project_floatingip.floating_ip.id
  instance_id  = ovh_cloud_project_instance.app_server.id
}

# Security Group for the server
resource "ovh_cloud_project_network_security_group" "app_security_group" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  name         = "hobby-app-sg"
  description  = "Security group for hobby Next.js application"
}

# Security Group Rules
resource "ovh_cloud_project_network_security_group_rule" "ssh_rule" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  security_group_id = ovh_cloud_project_network_security_group.app_security_group.id
  protocol          = "TCP"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  direction         = "IN"
}

resource "ovh_cloud_project_network_security_group_rule" "http_rule" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  security_group_id = ovh_cloud_project_network_security_group.app_security_group.id
  protocol          = "TCP"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  direction         = "IN"
}

resource "ovh_cloud_project_network_security_group_rule" "https_rule" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  security_group_id = ovh_cloud_project_network_security_group.app_security_group.id
  protocol          = "TCP"
  port_range_min    = 443
  port_range_max    = 443
  remote_ip_prefix  = "0.0.0.0/0"
  direction         = "IN"
}

# Attach security group to instance
resource "ovh_cloud_project_network_security_group_attach" "attach_sg" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  security_group_id = ovh_cloud_project_network_security_group.app_security_group.id
  instance_id       = ovh_cloud_project_instance.app_server.id
}

# Object Storage Container for static assets (optional)
resource "ovh_cloud_project_container" "static_assets" {
  service_name = data.ovh_cloud_project.project.service_name
  region       = data.ovh_cloud_project_region.region.name
  name         = "hobby-app-static"
  container_type = "public"
}

# Outputs
output "server_ip" {
  description = "Public IP address of the server"
  value       = ovh_cloud_project_floatingip.floating_ip.ip
}

output "server_id" {
  description = "ID of the created server"
  value       = ovh_cloud_project_instance.app_server.id
}

output "ssh_command" {
  description = "SSH command to connect to the server"
  value       = "ssh ubuntu@${ovh_cloud_project_floatingip.floating_ip.ip}"
}

output "static_storage_url" {
  description = "URL for static assets storage"
  value       = ovh_cloud_project_container.static_assets.container_url
} 