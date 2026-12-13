output "staging_website_url" {
  description = "HTTPS URL for the staging environment."
  value       = "https://${aws_cloudfront_distribution.staging.domain_name}"
}

output "production_website_url" {
  description = "HTTPS URL for the production environment."
  value       = "https://${aws_cloudfront_distribution.production.domain_name}"
}

output "staging_bucket_name" {
  value = aws_s3_bucket.staging_site.bucket
}

output "production_bucket_name" {
  value = aws_s3_bucket.production_site.bucket
}

output "staging_pipeline_name" {
  value = aws_codepipeline.staging.name
}

output "production_pipeline_name" {
  value = aws_codepipeline.production.name
}

output "github_connection_arn" {
  description = "Complete the connection authorization in AWS Console before expecting GitHub triggers to work."
  value       = aws_codestarconnections_connection.github.arn
}

output "cloudwatch_dashboard_name" {
  value = aws_cloudwatch_dashboard.uc11.dashboard_name
}
