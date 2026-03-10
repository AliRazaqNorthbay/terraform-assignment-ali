variable "static_assets_bucket_name" {
  description = "Static assets S3 bucket name"
  type        = string
}

variable "static_assets_bucket_arn" {
  description = "Static assets S3 bucket ARN"
  type        = string
}

variable "alb_dns_name" {
  description = "ALB DNS name for dynamic origin"
  type        = string
}

variable "logs_bucket_name" {
  description = "S3 bucket name for CloudFront logs"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

