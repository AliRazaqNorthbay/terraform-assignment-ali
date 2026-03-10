# ALB Security Group
resource "aws_security_group" "alb" {
  name        = "ecom-alb-sg"
  description = "ALB security group"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "ecom-alb-sg"
    Tier = "alb"
  })
}

# Ingress: HTTP/HTTPS from allowed CIDRs
resource "aws_security_group_rule" "alb_ingress_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = var.alb_ingress_cidrs
  security_group_id = aws_security_group.alb.id
}

resource "aws_security_group_rule" "alb_ingress_https" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = var.alb_ingress_cidrs
  security_group_id = aws_security_group.alb.id
}

# Egress: HTTP/HTTPS (ultimately to app tier via app SG ingress only)
resource "aws_security_group_rule" "alb_egress_http" {
  type              = "egress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.alb.id
}

resource "aws_security_group_rule" "alb_egress_https" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.alb.id
}
# Ingress: from ALB SG (HTTP/HTTPS)
resource "aws_security_group_rule" "app_ingress_http" {
  type                     = "ingress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.alb.id
  security_group_id        = aws_security_group.app.id
}

resource "aws_security_group_rule" "app_ingress_https" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.alb.id
  security_group_id        = aws_security_group.app.id
}
# App Security Group
resource "aws_security_group" "app" {
  name        = "ecom-app-sg"
  description = "App tier security group"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "ecom-app-sg"
    Tier = "app"
  })
}



# Egress: App -> MySQL (RDS)
resource "aws_security_group_rule" "app_egress_mysql" {
  type              = "egress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.app.id
}

# Egress: App -> Redis
resource "aws_security_group_rule" "app_egress_redis" {
  type              = "egress"
  from_port         = 6379
  to_port           = 6379
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.app.id
}

# Egress: App -> Internet over HTTPS (via NAT)
resource "aws_security_group_rule" "app_egress_https_internet" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.app.id
}

# RDS Security Group
resource "aws_security_group" "rds" {
  name        = "ecomm-rds-sg"
  description = "RDS MySQL security group"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "ecom-rds-sg"
    Tier = "data"
  })
}

# Ingress: MySQL from App SG only
resource "aws_security_group_rule" "rds_ingress_mysql" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.app.id
  security_group_id        = aws_security_group.rds.id
}

# Redis Security Group
resource "aws_security_group" "redis" {
  name        = "ecom-redis-sg"
  description = "ElastiCache Redis security group"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "ecom-redis-sg"
    Tier = "cache"
  })
}

# Ingress: Redis from App SG only
resource "aws_security_group_rule" "redis_ingress" {
  type                     = "ingress"
  from_port                = 6379
  to_port                  = 6379
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.app.id
  security_group_id        = aws_security_group.redis.id
}

