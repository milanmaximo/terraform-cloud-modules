terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

resource "aws_secretsmanager_secret" "main" {
  name                    = var.secret_name
  description             = var.description
  kms_key_id              = var.kms_key_id
  recovery_window_in_days = var.recovery_window_in_days

  dynamic "replica" {
    for_each = var.replica_regions
    content {
      region     = replica.value.region
      kms_key_id = replica.value.kms_key_id
    }
  }

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "main" {
  count = var.secret_string != "" || var.secret_binary != "" ? 1 : 0

  secret_id     = aws_secretsmanager_secret.main.id
  secret_string = var.secret_string != "" ? var.secret_string : null
  secret_binary = var.secret_binary != "" ? var.secret_binary : null
}

resource "aws_secretsmanager_secret_rotation" "main" {
  count = var.enable_rotation ? 1 : 0

  secret_id           = aws_secretsmanager_secret.main.id
  rotation_lambda_arn = var.rotation_lambda_arn

  rotation_rules {
    automatically_after_days = var.rotation_days
    duration                 = var.rotation_duration
    schedule_expression      = var.rotation_schedule_expression
  }
}

resource "aws_secretsmanager_secret_policy" "main" {
  count = var.secret_policy != "" ? 1 : 0

  secret_arn = aws_secretsmanager_secret.main.arn
  policy     = var.secret_policy
}

resource "aws_cloudwatch_metric_alarm" "rotation_failed" {
  count = var.enable_rotation_alarm ? 1 : 0

  alarm_name          = "${var.secret_name}-rotation-failed"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "RotationFailedCount"
  namespace           = "AWS/SecretsManager"
  period              = 300
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Secret rotation failed"
  alarm_actions       = var.alarm_actions

  dimensions = {
    SecretId = aws_secretsmanager_secret.main.id
  }

  tags = var.tags
}
