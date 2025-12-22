terraform {
backend "s3" {
    bucket         = "terraform-state-ecs-2115-fargate"  # Change this to your unique bucket name
    key            = "ecs-fargate/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "ecs-app-terraform-state"
  }
}