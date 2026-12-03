output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.alb_dns_name
}

output "api_url" {
  description = "Public API endpoint via Route 53"
  value       = "https://${var.api_subdomain}"
}

output "amplify_app_id" {
  description = "Amplify Frontend App ID"
  value       = module.amplify.amplify_app_id
}

output "aurora_endpoint" {
  description = "Aurora MySQL writer endpoint"
  value       = module.aurora.cluster_endpoint
}

output "ecr_repository_urls" {
  description = "ECR Repository URLs"
  value       = module.ecr.repository_urls
}

/*
output "github_actions_iam_role_arn" {
  description = "Role ARN for GitHub Actions CI/CD to assume"
  value       = module.oidc_github.github_actions_role_arn
}
*/