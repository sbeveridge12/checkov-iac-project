# Training-only Terraform. This project uses static scanning; do NOT deploy.
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Placeholder bucket name: not intended to be created in AWS.
resource "aws_s3_bucket" "training" {
  bucket = "replace-with-unique-checkov-training-bucket"
}

# CKV_AWS_53, 54, 55, 56: four public-access protections.
resource "aws_s3_bucket_public_access_block" "training" {
  bucket = aws_s3_bucket.training.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# CKV_AWS_24: SSH must not be open to the internet.
# The subnet below is illustrative, not a production network design.
resource "aws_security_group" "training" {
  name        = "checkov-training-ssh"
  description = "Demonstration security group with restricted SSH"

  ingress {
    description = "Training-only example: restrict SSH to an internal subnet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"]
  }
}
