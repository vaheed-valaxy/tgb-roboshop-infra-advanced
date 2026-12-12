locals {
  resource_name = "${var.project}-${var.env}"

  common_tags = {
    Project     = var.project
    Environment = var.env
    Terraform   = "True"
  }

  bastion_sg_name = "${local.resource_name}-bastion-sg"
  bastion_sg_id   = module.bastion_sg.sg_id
  alb_sg_name     = "${local.resource_name}-alb-sg"

  eks_cluster_name       = "${local.resource_name}-eks-cluster"            # roboshop-dev-eks-cluster
  eks_cluster_subnet_ids = module.vpc.private_subnet_ids
  eks_node_subnet_ids    = module.vpc.private_subnet_ids

  eks_vpc_public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
    "kubernetes.io/cluster/${local.eks_cluster_name}" = "owned"          # "shared"
  }

  eks_vpc_private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
    "kubernetes.io/cluster/${local.eks_cluster_name}" = "owned"           # "shared"
  }

  node_auto_scaler_tags = {
    "k8s.io/cluster-autoscaler/enabled"                   = "true"
    "k8s.io/cluster-autoscaler/${local.eks_cluster_name}" = "owned"
  }

  aws_secret_name = "/${var.project}/${var.env}/secret-credentials"      # /roboshop/dev/secret-credentials

  # RDS Variables
  identifier                 = "${local.resource_name}-mysql"
  availability_zone          = module.vpc.availability_zones[0]
  roboshop_secret_json      = jsondecode(data.aws_secretsmanager_secret_version.roboshop_secret_value.secret_string)
  db_subnet_group_name       = "${local.resource_name}-mysql-rds-db-subnet-group"
  
  # rds_vpc_security_group_ids = [module.eks.cluster_security_group_id, module.bastion_sg.sg_id]

  roboshop_microservices = {
    catalogue = {
      tg_name       = "${local.resource_name}-catalogue-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/api/catalogue", "/api/catalogue/*"]                        # ["/api/catalogue*"]
      priority      = 100

      url_rewrite = {
        regex   = "^/api/catalogue/?(.*)$"
        replace = "/$1"
      }
    }

    user = {
      tg_name       = "${local.resource_name}-user-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/api/user*", "/api/user/*"]                          # ["/api/user*"]   
      priority      = 110

      url_rewrite = {
        regex   = "^/api/user/?(.*)$"
        replace = "/$1"
      }
    }

    cart = {
      tg_name       = "${local.resource_name}-cart-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/api/cart", "/api/cart/*"]                          # ["/api/cart*"]  
      priority      = 120

      url_rewrite = {
        regex   = "^/api/cart/?(.*)$"
        replace = "/$1"
      }
    }

    shipping = {
      tg_name       = "${local.resource_name}-shipping-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/api/shipping", "/api/shipping/*"]                     # ["/api/shipping*"]  
      priority      = 130

      url_rewrite = {
        regex   = "^/api/shipping/?(.*)$"
        replace = "/$1"
      }
    }

    payment = {
      tg_name       = "${local.resource_name}-payment-tg"
      port          = 8080
      health_path   = "/health"
      path_patterns = ["/api/payment", "/api/payment/*"]                      # ["/api/payment*"]  
      priority      = 140

      url_rewrite = {
        regex   = "^/api/payment/?(.*)$"
        replace = "/$1"
      }
    }
  }

} # locals
