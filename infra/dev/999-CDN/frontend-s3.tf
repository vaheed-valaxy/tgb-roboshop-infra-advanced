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
    resources = ["${aws_s3_bucket.frontend.arn}/*"]
      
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
  bucket = aws_s3_bucket.frontend.id
  policy = data.aws_iam_policy_document.frontend_bucket.json

  depends_on = [module.s3]
}
