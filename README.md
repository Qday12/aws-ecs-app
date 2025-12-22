# Bootstrap (one-time setup)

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