# AWS Configuration
aws_region = "eu-central-1"

# Project Configuration
project_name = "ecs-app-terraform"
environment  = "dev"

# Common Tags (will be applied to all resources via default_tags)
common_tags = {
  project     = "static-website"
  managed_by  = "terraform"
  environment = "dev"
}

# VPC Configuration
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["eu-central-1a", "eu-central-1b"]
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]

# ECS Configuration
container_cpu    = 256
container_memory = 512
container_port   = 8080
desired_count    = 1
max_count        = 2

# Docker Image
docker_image_tag = "latest"

# IAM
github_org  = "qday12"
github_repo = "aws-ecs-app"
