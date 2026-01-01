# Dev Environment Configuration

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment this after creating the S3 bucket and DynamoDB table
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "dev/terraform.tfstate"
  #   region         = "eu-west-2"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "dev"
      ManagedBy   = "terraform"
      Project     = var.project_name
    }
  }
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  environment        = "dev"
  vpc_cidr           = var.vpc_cidr
  az_count           = 2
  enable_nat_gateway = true
  single_nat_gateway = true  # Cost saving for dev
}

# ECS Module
module "ecs" {
  source = "../../modules/ecs"

  environment        = "dev"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  container_port            = 80
  health_check_path         = "/health"
  enable_container_insights = false  # Cost saving for dev
  use_spot                  = true   # Cost saving for dev
  log_retention_days        = 7
}

# RDS Module
module "rds" {
  source = "../../modules/rds"

  environment             = "dev"
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  allowed_security_groups = [module.ecs.ecs_tasks_security_group_id]

  database_name    = var.database_name
  master_username  = var.db_username
  master_password  = var.db_password

  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  multi_az                    = false
  backup_retention_period     = 1
  enable_performance_insights = false
}
