output "static_bucket_name" {
  value       = aws_s3_bucket.static.bucket
  description = "Static assets bucket name"
}

output "static_bucket_arn" {
  value       = aws_s3_bucket.static.arn
  description = "Static assets bucket ARN"
}

output "logs_bucket_name" {
  value       = aws_s3_bucket.logs.bucket
  description = "Logs bucket name"
}

output "logs_bucket_arn" {
  value       = aws_s3_bucket.logs.arn
  description = "Logs bucket ARN"
}

