# iam.tf - Complete IAM configuration for GitHub Actions OIDC
# All variables, resources, and outputs in one file

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
}

# ===================================
# VARIABLES (Local to this file)
# ===================================

locals {
  project_name            = "aws-ecs-app"
  environment             = "dev"
  aws_region              = "eu-central-1"
  github_repository       = "Qday12/aws-ecs-app"
  terraform_state_bucket  = "ecs-app-terraform-2115-state"
  terraform_lock_table    = "ecs-app-terraform-state"
}

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# PLAN ROLE (Read-only)
resource "aws_iam_role" "github_plan" {
  name = "${local.project_name}-${local.environment}-github-plan-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = data.aws_iam_openid_connect_provider.github.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${local.github_repository}:*"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "${local.project_name}-${local.environment}-github-plan-role"
    Environment = local.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy" "github_plan_policy" {
  name = "${local.project_name}-${local.environment}-plan-policy"
  role = aws_iam_role.github_plan.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${local.terraform_state_bucket}",
          "arn:aws:s3:::${local.terraform_state_bucket}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:DeleteItem"
        ]
        Resource = "arn:aws:dynamodb:${local.aws_region}:*:table/${local.terraform_lock_table}"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:Describe*",
          "ecs:Describe*",
          "ecs:List*",
          "ecr:Describe*",
          "ecr:List*",
          "ecr:GetAuthorizationToken",
          "ecr:GetLifecyclePolicy",
          "ecr:GetRepositoryPolicy",
          "elasticloadbalancing:Describe*",
          "logs:Describe*",
          "logs:List*",
          "iam:Get*",
          "iam:List*",
          "autoscaling:Describe*",
          "application-autoscaling:Describe*",
          "application-autoscaling:ListTagsForResource",
          "cloudwatch:Describe*",
          "cloudwatch:List*"
        ]
        Resource = "*"
      }
    ]
  })
}

# APPLY ROLE (Full permissions)
resource "aws_iam_role" "github_apply" {
  name = "${local.project_name}-${local.environment}-github-apply-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = data.aws_iam_openid_connect_provider.github.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${local.github_repository}:*"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "${local.project_name}-${local.environment}-github-apply-role"
    Environment = local.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy" "github_apply_policy" {
  name = "${local.project_name}-${local.environment}-apply-policy"
  role = aws_iam_role.github_apply.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:*"
        Resource = [
          "arn:aws:s3:::${local.terraform_state_bucket}",
          "arn:aws:s3:::${local.terraform_state_bucket}/*"
        ]
      },
      {
        Effect   = "Allow"
        Action   = "dynamodb:*"
        Resource = "arn:aws:dynamodb:${local.aws_region}:*:table/${local.terraform_lock_table}"
      },
      {
        Effect   = "Allow"
        Action   = "ec2:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "ecs:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "ecr:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "elasticloadbalancing:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "logs:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "iam:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "autoscaling:*",
          "application-autoscaling:*"
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "cloudwatch:*"
        Resource = "*"
      }
    ]
  })
}

# OUTPUTS
output "github_plan_role_arn" {
  description = "ARN of the GitHub Actions plan role"
  value       = aws_iam_role.github_plan.arn
}

output "github_apply_role_arn" {
  description = "ARN of the GitHub Actions apply role"
  value       = aws_iam_role.github_apply.arn
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = data.aws_iam_openid_connect_provider.github.arn
}