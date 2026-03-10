resource "aws_db_subnet_group" "this" {
  name       = "ecom-rds-subnet-group"
  subnet_ids = var.data_subnet_ids

  tags = merge(var.tags, {
    Name = "ecom-rds-subnet-group"
  })
}

resource "aws_db_instance" "this" {
  identifier              = "ecom-mysql"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = var.db_instance_class
  db_name                 = var.db_name
  username                = var.db_username
  password                = var.db_password
  allocated_storage       = var.allocated_storage
  max_allocated_storage   = var.max_allocated_storage
  multi_az                = var.multi_az
  storage_encrypted       = true
  backup_retention_period = var.backup_retention_period
  deletion_protection     = true
  auto_minor_version_upgrade = true
  apply_immediately          = false

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false

  tags = merge(var.tags, {
    Name = "ecommerce-rds-mysql"
  })
}

