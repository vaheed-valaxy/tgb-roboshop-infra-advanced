# ====================================================== #
# OAC for the S3 origin
# ====================================================== #
resource "aws_cloudfront_origin_access_control" "frontend_oac" {
  name                              = "${var.project}-${var.env}-frontend-oac"          # "roboshop-frontend-oac"
  description                       = "Access control for RoboShop frontend S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# =================================================================== #
# Create VPC Origin
# =================================================================== #
resource "aws_cloudfront_vpc_origin" "roboshop_internal_alb_vpc_origin" {

  vpc_origin_endpoint_config {
    name = "${var.project}-${var.env}-internal-alb-origin"     # roboshop-dev-internal-alb-origin
    arn = local.alb_arn

    http_port  = 80
    https_port = 443

    origin_protocol_policy = "http-only"

    origin_ssl_protocols {
      items    = ["TLSv1.2"]
      quantity = 1
    }
  }
}

# ====================================================== #
# Get VPC Origin Security Group
# ====================================================== #
# This SG is created automatically by AWS when VPC-ORIGIN is created
  
data "aws_security_group" "cloudfront_vpc_origin_sg" {
  filter {
    name   = "group-name"
    values = ["CloudFront-VPCOrigins-Service-SG"]
  }

  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }

  depends_on = [aws_cloudfront_vpc_origin.roboshop_internal_alb_vpc_origin]
}
  
# ================================================================================ #
# Allow CloudFront VPC Origin to access the internal ALB
# ================================================================================ #
resource "aws_vpc_security_group_ingress_rule" "cloudfront_to_internal_alb" {
  description = "Allow CloudFront VPC Origin to access internal ALB"
  
  security_group_id = local.internal_alb_sg_id          
  referenced_security_group_id = data.aws_security_group.cloudfront_vpc_origin_sg.id

  ip_protocol = "tcp"

  from_port = 80
  to_port   = 80
}

# ====================================================== #
# Create Cloudfront Distribution
# ====================================================== #
# Retrieve managed Policies
data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "all_viewer" {
  name = "Managed-AllViewer"
}


# -------------------- 
# Create Distribution
# -------------------- 
resource "aws_cloudfront_distribution" "roboshop" {
  enabled         = true
  is_ipv6_enabled = true

  comment             = "RoboShop Frontend Distribution"
  default_root_object = "index.html"

  # ==========================================
  # ORIGIN 1 - S3
  # ==========================================

  origin {
    domain_name = module.s3.bucket_regional_domain_name
    origin_id   = "roboshop-s3-origin"

    origin_access_control_id = aws_cloudfront_origin_access_control.frontend_oac.id
  }

  # ==========================================
  # ORIGIN 2 - INTERNAL ALB
  # ==========================================

  origin {
    domain_name = local.alb_dns_name
    origin_id   = "roboshop-internal-alb-origin"

    vpc_origin_config {
      vpc_origin_id = aws_cloudfront_vpc_origin.roboshop_internal_alb_vpc_origin.id

      origin_read_timeout      = 60
      origin_keepalive_timeout = 5
    }
  }

  # ==========================================
  # DEFAULT BEHAVIOR - S3
  # ==========================================

  default_cache_behavior {
    target_origin_id = "roboshop-s3-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = [ "GET", "HEAD", "OPTIONS" ]
    cached_methods = [ "GET", "HEAD" ]
      
    cache_policy_id = data.aws_cloudfront_cache_policy.caching_optimized.id
    compress = true
  }

  # ==========================================
  # API BEHAVIOR - INTERNAL ALB
  # ==========================================

  ordered_cache_behavior {
    path_pattern = "/api/*"
    target_origin_id = "roboshop-internal-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = [ "DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT" ]
    cached_methods = [ "GET", "HEAD" ]
      
    cache_policy_id = data.aws_cloudfront_cache_policy.caching_disabled.id
    # For sending headers, query strings
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer.id

    compress = true
  }

  # ==========================================
  # RESTRICTIONS
  # ==========================================

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # ==========================================
  # SSL
  # ==========================================

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  price_class = "PriceClass_200"

  # viewer_certificate {
  #   acm_certificate_arn = local.certificate_arn
  #   ssl_support_method  = "sni-only"
  # }

  tags = {
    Name        = "${var.project}-${var.env}-cloudfront"     # roboshop-dev-cloudfront
    Environment = "dev"
    ManagedBy   = "Terraform"
  }

}
