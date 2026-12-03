output "certificate_arn" {
  description = "The ARN of the validated ACM certificate"
  value       = aws_acm_certificate_validation.cert.certificate_arn
}

output "hosted_zone_id" {
  description = "The Route 53 Hosted Zone ID"
  value       = data.aws_route53_zone.primary.zone_id
}

output "api_fqdn" {
  description = "The fully qualified domain name for the API"
  value       = aws_route53_record.api.fqdn
}
