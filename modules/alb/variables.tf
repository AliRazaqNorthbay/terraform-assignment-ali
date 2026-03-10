variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "ALB security group ID"
  type        = string
}

variable "access_logs_bucket_name" {
  description = "S3 bucket name for ALB access logs"
  type        = string
}

variable "access_logs_prefix" {
  description = "Prefix for ALB access logs in S3 bucket"
  type        = string
  default     = "alb"  # Remove the trailing slash here
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

