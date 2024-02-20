terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

resource "aws_sqs_queue" "main" {
  name                       = var.queue_name
  fifo_queue                 = var.fifo_queue
  content_based_deduplication = var.fifo_queue ? var.content_based_deduplication : null
  deduplication_scope        = var.fifo_queue ? var.deduplication_scope : null
  fifo_throughput_limit      = var.fifo_queue ? var.fifo_throughput_limit : null

  delay_seconds              = var.delay_seconds
  max_message_size           = var.max_message_size
  message_retention_seconds  = var.message_retention_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds
  visibility_timeout_seconds = var.visibility_timeout_seconds

  kms_master_key_id                 = var.enable_encryption ? var.kms_master_key_id : null
  kms_data_key_reuse_period_seconds = var.enable_encryption ? var.kms_data_key_reuse_period_seconds : null

  redrive_policy = var.enable_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = var.max_receive_count
  }) : null

  tags = var.tags
}

resource "aws_sqs_queue" "dlq" {
  count = var.enable_dlq ? 1 : 0

  name                       = "${var.queue_name}-dlq"
  fifo_queue                 = var.fifo_queue
  message_retention_seconds  = var.dlq_message_retention_seconds

  kms_master_key_id                 = var.enable_encryption ? var.kms_master_key_id : null
  kms_data_key_reuse_period_seconds = var.enable_encryption ? var.kms_data_key_reuse_period_seconds : null

  tags = merge(var.tags, { Purpose = "DLQ" })
}

resource "aws_sqs_queue_policy" "main" {
  count = var.queue_policy != "" ? 1 : 0

  queue_url = aws_sqs_queue.main.id
  policy    = var.queue_policy
}

resource "aws_sqs_queue_redrive_allow_policy" "main" {
  count = var.enable_dlq ? 1 : 0

  queue_url = aws_sqs_queue.dlq[0].id

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.main.arn]
  })
}

resource "aws_cloudwatch_metric_alarm" "queue_depth" {
  count = var.enable_queue_depth_alarm ? 1 : 0

  alarm_name          = "${var.queue_name}-queue-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.queue_depth_alarm_evaluation_periods
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = var.queue_depth_alarm_period
  statistic           = "Average"
  threshold           = var.queue_depth_alarm_threshold
  alarm_description   = "This metric monitors SQS queue depth"
  alarm_actions       = var.alarm_actions

  dimensions = {
    QueueName = aws_sqs_queue.main.name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "dlq_depth" {
  count = var.enable_dlq && var.enable_dlq_alarm ? 1 : 0

  alarm_name          = "${var.queue_name}-dlq-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = 300
  statistic           = "Average"
  threshold           = var.dlq_alarm_threshold
  alarm_description   = "This metric monitors SQS DLQ depth"
  alarm_actions       = var.alarm_actions

  dimensions = {
    QueueName = aws_sqs_queue.dlq[0].name
  }

  tags = var.tags
}
