variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "project_name" {
  description = "Project name tag"
  type        = string
  default     = "Terraform-Final-Assessment"
}

variable "environment" {
  description = "Environment name tag"
  type        = string
  default     = "Production"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}


variable "azs" {
  description = "List of Availability Zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}
variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets (Web Tier)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "app_subnet_cidrs" {
  description = "List of CIDR blocks for app subnets (Application Tier)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "data_subnet_cidrs" {
  description = "List of CIDR blocks for data subnets (Database Tier)"
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "allowed_http_cidrs" {
  description = "CIDR blocks allowed to access ALB HTTP/HTTPS"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}


variable "static_assets_bucket_name" {
  description = "S3 bucket name for static assets"
  type        = string
  default     = "my-ecommerce-prod-ali-default"
}

variable "logs_bucket_name" {
  description = "S3 bucket name for logs"
  type        = string
  default     = "my-ecommerce-logs-ali-default"
}

variable "db_name" {
  description = "RDS database name"
  type        = string
  default     = "ecommercedb"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "adminali"
}

variable "db_allocated_storage" {
  description = "RDS initial storage (GB)"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "RDS max storage (GB)"
  type        = number
  default     = 100
}

variable "db_backup_retention" {
  description = "RDS backup retention period (days)"
  type        = number
  default     = 7
}

variable "db_multi_az" {
  description = "Enable Multi-AZ RDS"
  type        = bool
  default     = true
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.medium"
}


variable "redis_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
}

variable "redis_engine_version" {
  description = "ElastiCache Redis engine version"
  type        = string
  default     = "7.0"
}


variable "instance_type" {
  description = "Instance type for app tier"
  type        = string
  default     = "t3.medium"
}

variable "asg_desired_capacity" {
  description = "Desired ASG capacity"
  type        = number
  default     = 2
}

variable "asg_min_size" {
  description = "Minimum ASG size"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum ASG size"
  type        = number
  default     = 4
}


variable "key_name" {
  description = "EC2 key pair name"
  type        = string
  default     = ""
}

