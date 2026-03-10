variable "project_name" {
  description = "Project name for naming and tagging"
  type        = string
}

variable "environment" {
  description = "Environment name for naming and tagging"
  type        = string
}

variable "db_name" {
  description = "Logical database name to include in the secret payload"
  type        = string
}

variable "tags" {
  description = "Common tags to apply to the secret"
  type        = map(string)
}

