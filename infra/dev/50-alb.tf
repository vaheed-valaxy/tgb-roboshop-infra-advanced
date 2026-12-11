# =========================================================================== #
# Security Group for ALB
# =========================================================================== #
module "alb_sg" {
  source = "git::https://github.com/vaheedgit26/Infra-1.0.git//modules/sg"

  vpc_id         = module.vpc.vpc_id
  sg_name        = local.alb_sg_name
  sg_description = "Roboshop internal ALB Security Group"

  common_tags    = local.common_tags
}

# =========================================================================== #
# Allow ALB traffic to frontend microservice(nodegroup) in EKS (8080)
# =========================================================================== #
resource "aws_security_group_rule" "alb_to_eks_nodegroup" {
  description = "Allow ALB traffic to frontend microservice"
  for_each = local.microservices

  type                     = "ingress"
  from_port                = each.value.port    # 8080    
  to_port                  = each.value.port    # 8080   
  protocol                 = "tcp"

  security_group_id        = module.eks.node_security_group_id
  source_security_group_id = module.alb_sg.sg_id

  # description = "Allow ALB traffic to ${each.key} microservice"
}

# =========================================================================== #
# ALB Module Calling
# =========================================================================== #
module "alb" {
  source = "git::https://github.com/vaheedgit26/Infra-1.0.git//modules/alb"

  alb_name     = "${local.resource_name}-alb"
  internal     = true
  alb_sg_ids   = [module.alb_sg.sg_id]
  subnets      = module.vpc.private_subnet_ids 

  target_type  = "ip"
  vpc_id       = module.vpc.vpc_id

  listener_mode = "http"    # https, http_to_https
  # acm_certificate_arn = var.acm_certificate_arn

  # services = local.microservices

  services = {
    frontend = {
      tg_name       = "${local.resource_name}-frontend-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/*"]
      priority      = 100
    }
  }

  project      = var.project
  env          = var.env
  common_tags  = local.common_tags

  depends_on = [
    module.alb_sg,
    aws_security_group_rule.cloudfront_to_alb,
    aws_security_group_rule.alb_to_eks_nodegroup  
  ]
}
