terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

resource "aws_sns_topic" "main" {
  name              = var.topic_name
  display_name      = var.display_name
  delivery_policy   = var.delivery_policy
  fifo_topic        = var.fifo_topic
  content_based_deduplication = var.fifo_topic ? var.content_based_deduplication : null

  kms_master_key_id = var.enable_encryption ? var.kms_master_key_id : null

  tags = var.tags
}

resource "aws_sns_topic_policy" "main" {
  count = var.topic_policy != "" ? 1 : 0

  arn    = aws_sns_topic.main.arn
  policy = var.topic_policy
}

resource "aws_sns_topic_subscription" "email" {
  count = length(var.email_addresses)

  topic_arn = aws_sns_topic.main.arn
  protocol  = "email"
  endpoint  = var.email_addresses[count.index]
}

resource "aws_sns_topic_subscription" "sms" {
  count = length(var.sms_numbers)

  topic_arn = aws_sns_topic.main.arn
  protocol  = "sms"
  endpoint  = var.sms_numbers[count.index]
}

resource "aws_sns_topic_subscription" "sqs" {
  count = length(var.sqs_queue_arns)

  topic_arn = aws_sns_topic.main.arn
  protocol  = "sqs"
  endpoint  = var.sqs_queue_arns[count.index]

  raw_message_delivery = var.sqs_raw_message_delivery
}

resource "aws_sns_topic_subscription" "lambda" {
  count = length(var.lambda_function_arns)

  topic_arn = aws_sns_topic.main.arn
  protocol  = "lambda"
  endpoint  = var.lambda_function_arns[count.index]
}

resource "aws_sns_topic_subscription" "https" {
  count = length(var.https_endpoints)

  topic_arn = aws_sns_topic.main.arn
  protocol  = "https"
  endpoint  = var.https_endpoints[count.index]

  raw_message_delivery = var.https_raw_message_delivery
}

resource "aws_cloudwatch_metric_alarm" "dlq" {
  count = var.enable_dlq_alarm ? 1 : 0

  alarm_name          = "${var.topic_name}-dlq-messages"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "NumberOfMessagesPublished"
  namespace           = "AWS/SNS"
  period              = 300
  statistic           = "Sum"
  threshold           = var.dlq_alarm_threshold
  alarm_description   = "This metric monitors SNS DLQ messages"
  alarm_actions       = var.dlq_alarm_actions

  dimensions = {
    TopicName = aws_sns_topic.main.name
  }

  tags = var.tags
}
