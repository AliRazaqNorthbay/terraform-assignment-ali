output "alb_arn" {
  value       = aws_lb.this.arn
  description = "ALB ARN"
}

output "alb_dns_name" {
  value       = aws_lb.this.dns_name
  description = "ALB DNS name"
}

output "target_group_arn" {
  value       = aws_lb_target_group.app.arn
  description = "Target group ARN"
}

output "alb_arn_suffix" {
  value       = aws_lb.this.arn_suffix
  description = "ALB ARN suffix for CloudWatch metrics"
}

output "target_group_arn_suffix" {
  value       = aws_lb_target_group.app.arn_suffix
  description = "ALB Target Group ARN suffix for CloudWatch metrics"
}

