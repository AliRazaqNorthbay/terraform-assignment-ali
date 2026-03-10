resource "aws_elasticache_subnet_group" "this" {
  name       = "ecom-redis-subnet-group"
  subnet_ids = var.data_subnet_ids

  tags = merge(var.tags, {
    Name = "ecom-redis-subnet-group"
  })
}

resource "aws_elasticache_replication_group" "this" {
  replication_group_id = lower(substr("${var.project_name}-${var.environment}-redis", 0, 40))
  description          = "Redis replication group for ${var.project_name}-${var.environment}"
  
  # ADD THIS LINE:
  num_cache_clusters   = 2 

  engine                      = "redis"
  engine_version              = var.redis_engine_version
  node_type                   = var.redis_node_type
  automatic_failover_enabled   = true
  multi_az_enabled             = true
  at_rest_encryption_enabled   = true
  transit_encryption_enabled   = true
  port                         = 6379

  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = [var.redis_sg_id]

  tags = merge(var.tags, {
    Name = "ecom-redis"
  })
}
