# =============================================================================
# Main Terraform Configuration for CI/CD Lab
# Network and infrastructure management alongside existing Docker Compose setup
# =============================================================================

terraform {
  required_version = ">= 1.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# Configure the Docker Provider
provider "docker" {
  host = var.docker_host
}

# Variables
variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "cicd-lab"
}

variable "docker_host" {
  description = "Docker daemon socket"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "base_dir" {
  description = "Base directory for docker volumes"
  type        = string
  default     = "/home/ubuntuadmin/cicd"
}

# Local values for common configurations
locals {
  common_labels = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
  }
  
  network_name = "${var.project_name}_${var.environment}"
  
  # Service configurations for reference
  services = {
    gitea = {
      port = 3000
      ssh_port = 2222
    }
    jenkins = {
      port = 8080
      agent_port = 50000
    }
    portainer = {
      port = 9000
    }
  }
}

# Create additional Docker network for Terraform-managed resources
resource "docker_network" "cicd_terraform_network" {
  name   = local.network_name
  driver = "bridge"
  
  # Use labels block syntax for Docker provider
  labels {
    label = "environment"
    value = var.environment
  }
  
  labels {
    label = "project"
    value = var.project_name
  }
  
  labels {
    label = "managed_by"
    value = "terraform"
  }
}

# Create a simple volume for shared data between services
resource "docker_volume" "shared_data" {
  name = "${var.project_name}_shared_${var.environment}"
  
  labels {
    label = "environment"
    value = var.environment
  }
  
  labels {
    label = "project"
    value = var.project_name
  }
}

# Local file to document the infrastructure
resource "local_file" "infrastructure_doc" {
  filename = "${var.base_dir}/terraform-managed-resources.txt"
  content = <<-EOT
    # Terraform-Managed Infrastructure for ${var.project_name}
    # Generated: ${timestamp()}
    
    Environment: ${var.environment}
    Project: ${var.project_name}
    
    ## Terraform-Created Resources:
    - Network: ${docker_network.cicd_terraform_network.name}
    - Volume: ${docker_volume.shared_data.name}
    
    ## Existing Docker Compose Services:
    - Gitea: http://localhost:${local.services.gitea.port}
    - Jenkins: http://localhost:${local.services.jenkins.port}
    - Portainer: http://localhost:${local.services.portainer.port}
    
    ## Integration Notes:
    - This Terraform configuration works alongside your existing docker-compose.yml
    - Run 'terraform plan' to see what changes would be made
    - Run 'terraform apply' to create additional infrastructure
    - Use Ansible playbooks for service monitoring and management
  EOT
}

# Outputs
output "terraform_network_name" {
  description = "Name of the Terraform-created Docker network"
  value       = docker_network.cicd_terraform_network.name
}

output "terraform_network_id" {
  description = "ID of the Terraform-created Docker network"
  value       = docker_network.cicd_terraform_network.id
}

output "shared_volume_name" {
  description = "Name of the shared data volume"
  value       = docker_volume.shared_data.name
}

output "service_urls" {
  description = "URLs to access the services"
  value = {
    gitea     = "http://localhost:${local.services.gitea.port}"
    jenkins   = "http://localhost:${local.services.jenkins.port}"
    portainer = "http://localhost:${local.services.portainer.port}"
  }
}

output "infrastructure_summary" {
  description = "Summary of infrastructure state"
  value = {
    environment      = var.environment
    project_name     = var.project_name
    terraform_network = docker_network.cicd_terraform_network.name
    shared_volume    = docker_volume.shared_data.name
    compose_services = keys(local.services)
    documentation    = local_file.infrastructure_doc.filename
  }
}
