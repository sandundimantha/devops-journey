terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# 1. Local Docker image  define 
resource "docker_image" "cloudpulse" {
  name         = "cloudpulse-api:latest"
  keep_locally = true
}

# 2. Terraform  Docker Container run 
resource "docker_container" "cloudpulse_server" {
  image = docker_image.cloudpulse.image_id
  name  = "cloudpulse-terraform-app"
  ports {
    internal = 8080
    external = 8080
  }
}