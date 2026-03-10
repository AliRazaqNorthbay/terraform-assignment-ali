variable "alb_arn_suffix" {
  description = "ALB ARN suffix for metrics"
  type        = string
}

variable "alb_target_group_arn_suffix" {
  description = "ALB Target Group ARN suffix for metrics"
  type        = string
}

variable "asg_name" {
  description = "Auto Scaling Group name"
  type        = string
}

variable "rds_identifier" {
  description = "RDS DB instance identifier"
  type        = string
}

variable "redis_replication_group_id" {
  description = "Redis replication group ID"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

