locals {

  s3_bucket_name = "${var.project}-${var.env}-frontend-789"     # roboshop-dev-frontend-789

  common_tags = {
    Project     = var.project
    Environment = var.env
    Terraform   = "True"
  }

}
