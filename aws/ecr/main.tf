terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

resource "aws_ecr_repository" "main" {
  name                 = var.repository_name
  image_tag_mutability = var.image_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  encryption_configuration {
    encryption_type = var.encryption_type
    kms_key         = var.kms_key_arn
  }

  tags = var.tags
}

resource "aws_ecr_lifecycle_policy" "main" {
  count = var.lifecycle_policy != "" ? 1 : 0

  repository = aws_ecr_repository.main.name
  policy     = var.lifecycle_policy
}

resource "aws_ecr_repository_policy" "main" {
  count = var.repository_policy != "" ? 1 : 0

  repository = aws_ecr_repository.main.name
  policy     = var.repository_policy
}

resource "aws_ecr_replication_configuration" "main" {
  count = length(var.replication_destinations) > 0 ? 1 : 0

  replication_configuration {
    rule {
      dynamic "destination" {
        for_each = var.replication_destinations
        content {
          region      = destination.value.region
          registry_id = destination.value.registry_id
        }
      }

      repository_filter {
        filter      = var.repository_name
        filter_type = "PREFIX_MATCH"
      }
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "image_scan_findings" {
  count = var.enable_scan_findings_alarm ? 1 : 0

  alarm_name          = "${var.repository_name}-scan-findings"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ImageScanFindingsCritical"
  namespace           = "AWS/ECR"
  period              = 300
  statistic           = "Maximum"
  threshold           = var.scan_findings_threshold
  alarm_description   = "Critical vulnerabilities found in ECR images"
  alarm_actions       = var.alarm_actions

  dimensions = {
    RepositoryName = aws_ecr_repository.main.name
  }

  tags = var.tags
}
