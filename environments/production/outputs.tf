output "rds_endpoint" {
  value       = module.rds.db_endpoint
  description = "RDS endpoint"
}


output "redis_primary_endpoint" {
  value       = module.elasticache.primary_endpoint_address
  description = "Redis primary endpoint"
}
output "alb_dns_name" {
  value       = module.alb.alb_dns_name
  description = "ALB DNS name"
}

output "cloudfront_domain_name" {
  value       = module.cf.cloudfront_domain_name
  description = "CloudFront distribution domain"
}




