terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "../../aws/vpc"

  vpc_name             = "${var.project_name}-vpc"
  vpc_cidr             = "10.0.0.0/16"
  availability_zones   = ["${var.aws_region}a", "${var.aws_region}b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  enable_nat_gateway   = true
  single_nat_gateway   = false

  tags = local.common_tags
}

module "alb" {
  source = "../../aws/alb"

  alb_name           = "${var.project_name}-alb"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  internal           = false
  enable_deletion_protection = false

  health_check_path     = "/health"
  health_check_interval = 30

  tags = local.common_tags
}

module "ecs" {
  source = "../../aws/ecs-fargate"

  cluster_name = var.project_name
  service_name = "${var.project_name}-web"
  task_family  = "${var.project_name}-web"
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids

  task_cpu    = "512"
  task_memory = "1024"

  container_definitions = jsonencode([{
    name  = "web"
    image = var.container_image
    portMappings = [{
      containerPort = 8080
      protocol      = "tcp"
    }]
    environment = [
      { name = "ENVIRONMENT", value = var.environment }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/aws/ecs/${var.project_name}"
        "awslogs-region"        = var.aws_region
        "awslogs-stream-prefix" = "web"
      }
    }
  }])

  container_name   = "web"
  container_port   = 8080
  target_group_arn = module.alb.target_group_arn

  enable_autoscaling = true
  min_capacity      = 2
  max_capacity      = 10

  tags = local.common_tags
}

module "rds" {
  source = "../../aws/rds-aurora"

  cluster_identifier = var.project_name
  engine_version     = "15.4"
  database_name      = var.database_name
  master_username    = var.database_username
  master_password    = var.database_password

  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  allowed_cidr_blocks = module.vpc.private_subnet_cidrs

  instance_class     = "db.serverless"
  instance_count     = 2

  serverless_min_capacity = 0.5
  serverless_max_capacity = 2

  backup_retention_period = 7
  preferred_backup_window = "03:00-04:00"

  tags = local.common_tags
}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
