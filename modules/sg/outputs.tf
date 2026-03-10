output "alb_sg_id" {
  value       = aws_security_group.alb.id
  description = "ALB security group ID"
}

output "app_sg_id" {
  value       = aws_security_group.app.id
  description = "App security group ID"
}

output "rds_sg_id" {
  value       = aws_security_group.rds.id
  description = "RDS security group ID"
}

output "redis_sg_id" {
  value       = aws_security_group.redis.id
  description = "Redis security group ID"
}

