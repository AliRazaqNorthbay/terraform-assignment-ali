output "asg_name" {
  value       = aws_autoscaling_group.app.name
  description = "Name of the app Auto Scaling Group"
}

