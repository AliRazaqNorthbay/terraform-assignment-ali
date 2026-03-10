output "vpc_id" {
  value       = aws_vpc.this.id
  description = "ID of the VPC"
}

output "public_subnet_ids" {
  value       = [for s in aws_subnet.public : s.id]
  description = "IDs of the public subnets"
}

output "app_subnet_ids" {
  value       = [for s in aws_subnet.app : s.id]
  description = "IDs of the app private subnets"
}

output "data_subnet_ids" {
  value       = [for s in aws_subnet.data : s.id]
  description = "IDs of the data private subnets"
}

output "vpc_flow_log_group_arn" {
  value       = aws_cloudwatch_log_group.vpc_flow_logs.arn
  description = "ARN of the VPC Flow Logs CloudWatch Log Group"
}

