variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "alb_ingress_cidrs" {
  description = "CIDR blocks allowed to access ALB (HTTP/HTTPS)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Common tags to apply"
  type        = map(string)
}

