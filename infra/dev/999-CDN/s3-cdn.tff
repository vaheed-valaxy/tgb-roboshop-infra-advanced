# ====================================================== #
# S3-MODULE Calling
# ====================================================== #
module "s3" {
  source = "git::https://github.com/vaheedgit26/Infra-1.0.git//modules/s3"      # Give the path to S3 MODULE accordingly

  s3_bucket_name = "roboshop-dev-frontend-789"               # local.s3_bucket_name 
  purpose = "cdn-frontend"

  project = var.project
  env     = var.env
  region  = var.region

  common_tags = local.common_tags
}

# ====================================================== #
# Cloudfront Trust Policy
# ====================================================== #
data "aws_iam_policy_document" "frontend_bucket" {

  statement {
    sid    = "AllowCloudFrontReadOnly"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = ["s3:GetObject"]
    resources = ["${module.s3.bucket_arn}/*"]
      
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"

      values = [aws_cloudfront_distribution.roboshop.arn]
    }
  }
}

# ====================================================== #
# Attach Policy to frontend S3 Bucket
# ====================================================== #
resource "aws_s3_bucket_policy" "frontend" {
  bucket = module.s3.bucket_id
  policy = data.aws_iam_policy_document.frontend_bucket.json

  depends_on = [module.s3]
}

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

# Create Distribution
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
