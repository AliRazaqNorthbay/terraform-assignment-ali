variable "app_subnet_ids" {
  description = "Private app subnet IDs"
  type        = list(string)
}

variable "app_sg_id" {
  description = "App security group ID"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for app servers"
  type        = string
}

variable "desired_capacity" {
  description = "Desired capacity for ASG"
  type        = number
}

variable "min_size" {
  description = "Minimum size for ASG"
  type        = number
}

variable "max_size" {
  description = "Maximum size for ASG"
  type        = number
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile name for EC2 instances"
  type        = string
}

variable "alb_target_group_arn" {
  description = "ALB target group ARN"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of the Secrets Manager secret for DB credentials"
  type        = string
}

variable "db_host" {
  description = "Database endpoint hostname"
  type        = string
}

variable "db_port" {
  description = "Database port"
  type        = number
}

variable "static_assets_bucket_name" {
  description = "S3 bucket name for static assets / app code"
  type        = string
}

variable "app_s3_key_prefix" {
  description = "S3 key prefix for application code (e.g. 'app/')"
  type        = string
  default     = "app/"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "key_name" {
  description = "Optional SSH key pair name for instances"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

