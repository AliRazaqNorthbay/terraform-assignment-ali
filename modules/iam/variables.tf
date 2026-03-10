variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "static_assets_bucket_arn" {
  description = "Static assets S3 bucket ARN"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of DB credentials secret"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

