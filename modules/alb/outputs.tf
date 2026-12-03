output "alb_id" {
  description = "The ID of the ALB"
  value       = aws_lb.main.id
}

output "alb_arn" {
  description = "The ARN of the ALB"
  value       = aws_lb.main.arn
}

output "alb_arn_suffix" {
  description = "The ARN suffix of the ALB for CloudWatch dimensions"
  value       = aws_lb.main.arn_suffix
}

output "alb_dns_name" {
  description = "The DNS name of the ALB"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "The canonical hosted zone ID of the ALB (for Route 53 alias record)"
  value       = aws_lb.main.zone_id
}

output "https_listener_arn" {
  description = "The ARN of the HTTPS listener"
  value       = aws_lb_listener.https.arn
}

output "auth_target_group_arn" {
  description = "Target group ARN for Auth Service"
  value       = aws_lb_target_group.auth.arn
}

output "cart_target_group_arn" {
  description = "Target group ARN for Cart Service"
  value       = aws_lb_target_group.cart.arn
}

output "wishlist_target_group_arn" {
  description = "Target group ARN for Wishlist Service"
  value       = aws_lb_target_group.wishlist.arn
}
