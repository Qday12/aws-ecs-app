
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}

# Networking Module
module "networking" {
  source = "./modules/networking"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# ECR Module
module "ecr" {
  source = "./modules/ecr"

  project_name = var.project_name
  environment  = var.environment
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "ecs_logs" {
  name              = "/ecs/${var.project_name}-${var.environment}"
  retention_in_days = 7
}

# Application Load Balancer Module
module "alb" {
  source = "./modules/alb"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.networking.vpc_id
  public_subnet_ids  = module.networking.public_subnet_ids
  container_port     = var.container_port
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  project_name         = var.project_name
  environment          = var.environment
  vpc_id               = module.networking.vpc_id
  private_subnet_ids   = module.networking.private_subnet_ids
  container_cpu        = var.container_cpu
  container_memory     = var.container_memory
  container_port       = var.container_port
  desired_count        = var.desired_count
  max_count            = var.max_count
  ecr_repository_url   = module.ecr.repository_url
  docker_image_tag     = var.docker_image_tag
  target_group_arn     = module.alb.target_group_arn
  alb_security_group_id = module.alb.alb_security_group_id
  cloudwatch_log_group = aws_cloudwatch_log_group.ecs_logs.name
  aws_region           = var.aws_region
}
