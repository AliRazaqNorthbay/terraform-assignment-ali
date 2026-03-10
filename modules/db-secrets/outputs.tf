output "db_username" {
  value       = random_password.username.result
  description = "Generated database username stored in Secrets Manager"
}

output "db_password" {
  value       = random_password.password.result
  description = "Generated database password stored in Secrets Manager"
}

output "db_credentials_secret_arn" {
  value       = aws_secretsmanager_secret.db_credentials.arn
  description = "ARN of the Secrets Manager secret holding DB credentials"
}

