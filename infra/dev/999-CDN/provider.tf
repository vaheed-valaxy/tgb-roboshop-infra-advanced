terraform {

  # required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.41.0, < 7.0"
      # version = ">= 6.0"
    }
  }

  # Remote Backend
  backend "s3" {
    bucket         = "roboshop-dev-tfstate-123"
    key            = "platform-addon/cdn/terraform.tfstate"
    region         = "us-east-1"
    use_lockfile   = true       # Enables native S3 state locking (Terraform 1.10+)
    # encrypt        = true
  }   

}  # terraform end

provider "aws" {
  region = var.region   # "us-east-1"
}
