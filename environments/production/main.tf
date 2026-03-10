# Root composition file for the Production environment.
# - Defines Terraform and AWS providers.
# - Calls all infrastructure modules (VPC, security groups, S3, RDS, ElastiCache, IAM,
#   ALB, EC2 ASG, CloudFront, monitoring) to build the full 3-tier e-commerce stack.
# - Wires module outputs into each other (VPC IDs, subnet IDs, SG IDs, ARNs, endpoints)
#   and applies common tags from the global tags module.

module "vpc" {
  source = "../../modules/vpc" # Uses the VPC module.

  vpc_cidr            = var.vpc_cidr
  azs                 = var.azs
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  data_subnet_cidrs   = var.data_subnet_cidrs
  enable_nat_per_az   = true
  tags                = local.common_tags
}

module "sg" {
  source = "../../modules/sg" # Uses the security groups module.

  vpc_id            = module.vpc.vpc_id # Uses the VPC ID from the VPC module.
  alb_ingress_cidrs = var.allowed_http_cidrs # Uses the allowed HTTP CIDRs from the variables file.
  tags              = local.common_tags # Uses the common tags from the global tags module.
}

module "s3" {
  source = "../../modules/s3" # Uses the S3 module.

  static_assets_bucket_name = var.static_assets_bucket_name
  logs_bucket_name          = var.logs_bucket_name
  tags                      = local.common_tags
}

# Provisions the RDS MySQL instance and its supporting infrastructure.
module "db_secrets" {
  source       = "../../modules/db-secrets"
  project_name = var.project_name
  environment  = var.environment
  db_name      = var.db_name
  tags         = local.common_tags
}

module "rds" {
  source = "../../modules/rds"

  vpc_id                  = module.vpc.vpc_id
  data_subnet_ids         = module.vpc.data_subnet_ids
  rds_sg_id               = module.sg.rds_sg_id
  db_name                 = var.db_name
  db_username             = module.db_secrets.db_username
  db_password             = module.db_secrets.db_password
  db_instance_class       = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  max_allocated_storage   = var.db_max_allocated_storage
  backup_retention_period = var.db_backup_retention
  multi_az                = var.db_multi_az
  project_name            = var.project_name
  environment             = var.environment
  tags                    = local.common_tags

  # Ensure secrets (generated in the db_secrets module) exist before creating RDS
  depends_on = [module.db_secrets]
}
# module "elasticache" – Redis cache
module "elasticache" {
  source = "../../modules/elasticache"

  data_subnet_ids        = module.vpc.data_subnet_ids
  redis_sg_id            = module.sg.redis_sg_id
  redis_node_type        = var.redis_node_type
  redis_engine_version   = var.redis_engine_version
  project_name           = var.project_name
  environment            = var.environment
  tags                   = local.common_tags
}

module "iam" {
  source = "../../modules/iam"

  project_name             = var.project_name
  environment              = var.environment
  static_assets_bucket_arn = module.s3.static_bucket_arn
  db_secret_arn            = module.db_secrets.db_credentials_secret_arn
  tags                     = local.common_tags
}

module "alb" {
  source = "../../modules/alb"

  vpc_id                  = module.vpc.vpc_id
  public_subnet_ids       = module.vpc.public_subnet_ids
  alb_sg_id               = module.sg.alb_sg_id
  access_logs_bucket_name = module.s3.logs_bucket_name
  access_logs_prefix      = "alb/"
  tags                    = local.common_tags
}

module "asg" {
  source = "../../modules/asg"

  app_subnet_ids            = module.vpc.app_subnet_ids
  app_sg_id                 = module.sg.app_sg_id
  instance_type             = var.instance_type
  desired_capacity          = var.asg_desired_capacity
  min_size                  = var.asg_min_size
  max_size                  = var.asg_max_size
  iam_instance_profile_name = module.iam.ec2_instance_profile_name
  alb_target_group_arn      = module.alb.target_group_arn
  db_secret_arn             = module.db_secrets.db_credentials_secret_arn
  db_host                   = module.rds.db_endpoint
  db_port                   = module.rds.db_port
  static_assets_bucket_name = module.s3.static_bucket_name
  app_s3_key_prefix         = "app/"
  aws_region                = var.aws_region
  project_name              = var.project_name
  environment               = var.environment
  key_name                  = var.key_name
  tags                      = local.common_tags
}

module "cf" {
  source = "../../modules/cf"

  static_assets_bucket_name      = module.s3.static_bucket_name
  static_assets_bucket_arn       = module.s3.static_bucket_arn
  alb_dns_name                   = module.alb.alb_dns_name
  logs_bucket_name               = module.s3.logs_bucket_name
  tags                           = local.common_tags
}

module "cw" {
  source = "../../modules/cw"

  alb_arn_suffix              = module.alb.alb_arn_suffix
  alb_target_group_arn_suffix = module.alb.target_group_arn_suffix
  asg_name                    = module.asg.asg_name
  rds_identifier              = module.rds.db_identifier
  redis_replication_group_id  = module.elasticache.replication_group_id
  tags                        = local.common_tags
}

