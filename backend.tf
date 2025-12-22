terraform {
backend "s3" {
    bucket         = "ecs-app-terraform-2115-state"  # Change this to your unique bucket name
    key            = "ecs-fargate/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "ecs-app-terraform-state"
  }
}