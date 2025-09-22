# Data source to get current AWS caller identity
data "aws_caller_identity" "current" {}

# Data source to get available availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Local values for common tags and naming
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = "InnovateMart-DevOps"
  }
  
  # Current timestamp for unique naming
  timestamp = formatdate("YYYY-MM-DD-hhmm", timestamp())
}

# Random string for unique resource naming
resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

# S3 bucket for Terraform state (optional but recommended for production)
resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.project_name}-terraform-state-${random_string.suffix.result}"

  tags = merge(local.common_tags, {
    Name        = "${var.project_name}-terraform-state"
    Description = "S3 bucket for Terraform state files"
  })
}

# S3 bucket versioning
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access to the S3 bucket
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}





# Output current AWS account information
output "current_aws_account_id" {
  description = "Current AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "current_aws_user_id" {
  description = "Current AWS user ID"
  value       = data.aws_caller_identity.current.user_id
}

output "terraform_state_bucket" {
  description = "S3 bucket name for Terraform state"
  value       = aws_s3_bucket.terraform_state.bucket
}

