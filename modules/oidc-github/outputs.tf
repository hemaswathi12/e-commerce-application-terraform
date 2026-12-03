output "github_actions_role_arn" {
  description = "IAM Role ARN to configure in GitHub Actions aws-actions/configure-aws-credentials"
  value       = aws_iam_role.github_actions.arn
}

output "oidc_provider_arn" {
  description = "GitHub OIDC provider ARN"
  value       = local.oidc_provider_arn
}
