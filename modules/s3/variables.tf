variable "static_assets_bucket_name" {
  description = "S3 bucket name for static assets"
  type        = string
}

variable "logs_bucket_name" {
  description = "S3 bucket name for ALB/CloudFront logs"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

