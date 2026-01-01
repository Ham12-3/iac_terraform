variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-2"  # London
}

variable "project_name" {
  description = "Project name for tagging"
  type        = string
  default     = "iac-terraform"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
}
