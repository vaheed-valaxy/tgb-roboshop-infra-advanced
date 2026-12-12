locals {

  s3_bucket_name = "${var.project}-${var.env}-frontend-789"     # roboshop-dev-frontend-789
  vpc_id = data.terraform_remote_state.vpc_eks.outputs.vpc_id
  alb_arn = data.terraform_remote_state.vpc_eks.outputs.alb_arn
  alb_dns_name = data.terraform_remote_state.vpc_eks.outputs.alb_dns_name
  internal_alb_sg_id = data.terraform_remote_state.vpc_eks.outputs.alb_sg_id

  common_tags = {
    Project     = var.project
    Environment = var.env
    Terraform   = "True"
  }

  roboshop_microservices = {
    catalogue = {
      tg_name       = "${local.resource_name}-catalogue-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/*"]
      priority      = 100
    }
    cart = {
      tg_name       = "${local.resource_name}-cart-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/*"]
      priority      = 100
    }
    shipping = {
      tg_name       = "${local.resource_name}-shipping-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/*"]
      priority      = 100
    }
    payment = {
      tg_name       = "${local.resource_name}-payment-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/*"]
      priority      = 100
    }
    user = {
      tg_name       = "${local.resource_name}-user-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/*"]
      priority      = 100
    }
  }

}
