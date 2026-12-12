output "roboshop_cloudfront_domain" {
  value = aws_cloudfront_distribution.roboshop.domain_name
}

output "roboshop_cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.roboshop.id
}

# output "roboshop_catalogue_target_group_arn" {
#   value = aws_lb_target_group.roboshop["catalogue"].arn
# }

# output "roboshop_user_target_group_arn" {
#   value = aws_lb_target_group.roboshop["user"].arn
# }

# output "roboshop_cart_target_group_arn" {
#   value = aws_lb_target_group.roboshop["cart"].arn
# }

# output "roboshop_shipping_target_group_arn" {
#   value = aws_lb_target_group.roboshop["shipping"].arn
# }

# output "roboshop_payment_target_group_arn" {
#   value = aws_lb_target_group.roboshop["payment"].arn
# }
