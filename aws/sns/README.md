# AWS SNS Module

Simple Notification Service for pub/sub messaging with multiple subscription types.

## Features

- Standard and FIFO topics
- Email, SMS, SQS, Lambda, HTTPS subscriptions
- KMS encryption at rest
- CloudWatch alarms for DLQ
- Custom delivery policies
- Raw message delivery options

## Usage

```hcl
module "notifications" {
  source = "../../aws/sns"

  topic_name   = "application-alerts"
  display_name = "Application Alerts"

  enable_encryption = true
  kms_master_key_id = "alias/aws/sns"

  email_addresses = [
    "oncall@example.com",
    "team@example.com"
  ]

  lambda_function_arns = [
    module.alert_processor.lambda_arn
  ]

  sqs_queue_arns = [
    module.queue.queue_arn
  ]

  enable_dlq_alarm     = true
  dlq_alarm_threshold  = 5
  dlq_alarm_actions    = [module.pagerduty.sns_topic_arn]

  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

## FIFO Topics

For strict ordering and deduplication:

```hcl
module "fifo_notifications" {
  source = "../../aws/sns"

  topic_name                  = "orders.fifo"
  fifo_topic                  = true
  content_based_deduplication = true

  sqs_queue_arns = [
    module.order_queue.queue_arn
  ]
}
```

## Subscription Types

### Email
Requires email confirmation after subscription.

### SMS
Sends text messages to phone numbers (additional charges apply).

### SQS
Fan-out pattern for distributed processing.

### Lambda
Trigger serverless functions on message publish.

### HTTPS
POST messages to HTTPS endpoints with SNS message format.

## Raw Message Delivery

Enable raw message delivery for SQS or HTTPS to receive original message format without SNS envelope:

```hcl
sqs_raw_message_delivery   = true
https_raw_message_delivery = true
```

## Encryption

All topics are encrypted by default using AWS managed keys. Use custom KMS keys:

```hcl
enable_encryption = true
kms_master_key_id = module.kms.key_id
```

## Cost

- Standard topics: $0.50 per million requests
- Email: $2.00 per 100,000 emails
- SMS: Varies by destination country
- FIFO topics: $0.50 per million requests
- No charge for Lambda, SQS, or HTTPS subscriptions
