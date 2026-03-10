locals {
  common_tags = {
    Project     = "Terraform-Final-Assessment-Ali"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

output "common_tags" {
  value = local.common_tags
}

