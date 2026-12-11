locals {

  s3_bucket_name = "${var.project}-${var.env}-frontend-789"     # roboshop-dev-frontend-789
  alb_arn = data.terraform_remote_state.eks.outputs.alb_arn
  vpc_id = data.terraform_remote_state_eks.outputs.vpc_id

  common_tags = {
    Project     = var.project
    Environment = var.env
    Terraform   = "True"
  }

}
