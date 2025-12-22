# ECS App Terraform

AWS ECS Fargate infrastructure with ALB, ECR, and VPC networking.

# Structure

```
ecs-app-terraform/
├── modules/
│   ├── networking/          # VPC, subnets, NAT gateway
│   ├── ecr/                  # ECR repository for Docker images
│   ├── alb/                  # Application Load Balancer
│   └── ecs/                  # ECS cluster, service, and task 
├── main.tf                   # Root module
├── variables.tf              # Input variables
├── outputs.tf                # Output values
├── versions.tf               # Terraform and provider versions
└── backend.tf                # Remote state configuration
```

# Requirements

- Terraform >= 1.6.0
- AWS CLI configured with appropriate credentials
- Docker (for building and pushing images)

# Quick Start

1. Clone and configure
```bash
git clone https://github.com/Qday12/ecs-app-terraform
cd ecs-app-terraform
nvim terraform.tfvars
```

2. Initialize
```bash
terraform init
```

3. Review
```bash
terraform plan
```

## 4. Bootstrap (one-time setup)

```bash
# Create S3 bucket for state
aws s3 mb s3://ecs-app-terraform-2115-state --region eu-central-1

# Enable versioning
aws s3api put-bucket-versioning \
    --bucket ecs-app-terraform-2115-state \
    --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
    --table-name ecs-app-terraform-state \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region eu-central-1
```
5. Apply
```bash
terraform apply
```
## 6. Login, build and push docker image to ecr
```bash
#take ecr url form outputs
#"408502715963.dkr.ecr.eu-central-1.amazonaws.com/ecs-app-terraform-dev"

## Login
aws ecr get-login-password --region eu-central-1 | docker login --username AWS --password-stdin 408502715963.dkr.ecr.eu-central-1.amazonaws.com
## build image
docker build -t ecs-app-terraform-dev .
## tag image
docker tag ecs-app-terraform-dev:latest 408502715963.dkr.ecr.eu-central-1.amazonaws.com/ecs-app-terraform-dev:latest
## push image
docker push 408502715963.dkr.ecr.eu-central-1.amazonaws.com/ecs-app-terraform-dev:latest
```

## 7. restart deployment
```bash
aws ecs update-service \
  --cluster ecs-app-terraform-dev-cluster \
  --service ecs-app-terraform-dev-service \
  --force-new-deployment \
  --region eu-central-1

## check status
aws ecs describe-services \
  --cluster ecs-app-terraform-dev-cluster \
  --services ecs-app-terraform-dev-service \
  --region eu-central-1 \
  --query 'services[0].[serviceName,status,runningCount,desiredCount]' \
  --output table

## OK:
##  ACTIVE
##  1
##  1
```

# Access application on URL provided by terraform output

# CloudWatch Logs

ECS container logs are stored in CloudWatch with 7-day retention.

View logs:
```bash
aws logs tail /ecs/ecs-app-terraform-dev --follow --region eu-central-1
```
# Destroy Resources

```bash
terraform destroy
```
