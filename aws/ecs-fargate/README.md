# AWS ECS Fargate Module

Production-ready ECS Fargate module with autoscaling and load balancer integration.

## Features

- ECS cluster with Container Insights
- Fargate and Fargate Spot capacity providers
- Task definition with execution and task roles
- ECS service with ALB integration
- Application Auto Scaling (CPU and memory)
- CloudWatch Logs integration
- Security groups with minimal permissions

## Usage

```hcl
module "ecs_fargate" {
  source = "../../aws/ecs-fargate"

  cluster_name = "production"
  service_name = "web-api"
  task_family  = "web-api"
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids

  task_cpu    = "512"
  task_memory = "1024"

  container_definitions = jsonencode([{
    name  = "web-api"
    image = "nginx:latest"
    portMappings = [{
      containerPort = 80
      protocol      = "tcp"
    }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/aws/ecs/production"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "web-api"
      }
    }
  }])

  container_name   = "web-api"
  container_port   = 80
  target_group_arn = module.alb.target_group_arn

  enable_autoscaling = true
  min_capacity      = 2
  max_capacity      = 10

  tags = {
    Environment = "production"
    Project     = "web-api"
  }
}
```

## Autoscaling

The module configures target tracking scaling for both CPU and memory:
- CPU target: 70%
- Memory target: 80%
- Min capacity: 2 tasks
- Max capacity: 10 tasks

## Capacity Providers

Uses Fargate and Fargate Spot with 1:4 weight ratio for cost optimization.
