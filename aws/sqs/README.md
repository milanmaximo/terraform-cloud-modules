# AWS SQS Module

Simple Queue Service for decoupled messaging with DLQ support and monitoring.

## Features

- Standard and FIFO queues
- Dead Letter Queue (DLQ) support
- KMS encryption at rest
- CloudWatch alarms for queue depth
- Long polling support
- Configurable message retention
- Visibility timeout configuration

## Usage

### Standard Queue

```hcl
module "task_queue" {
  source = "../../aws/sqs"

  queue_name                = "task-processing"
  delay_seconds             = 0
  max_message_size          = 262144
  message_retention_seconds = 345600  # 4 days
  receive_wait_time_seconds = 10      # Long polling
  visibility_timeout_seconds = 60

  enable_encryption = true
  kms_master_key_id = module.kms.key_id

  enable_dlq       = true
  max_receive_count = 3

  enable_queue_depth_alarm = true
  queue_depth_alarm_threshold = 1000
  alarm_actions = [module.sns.topic_arn]

  enable_dlq_alarm = true
  dlq_alarm_threshold = 1

  tags = {
    Environment = "production"
    Purpose     = "task-processing"
  }
}
```

### FIFO Queue

```hcl
module "order_queue" {
  source = "../../aws/sqs"

  queue_name                  = "orders.fifo"
  fifo_queue                  = true
  content_based_deduplication = true
  deduplication_scope         = "messageGroup"
  fifo_throughput_limit       = "perMessageGroupId"

  visibility_timeout_seconds = 300

  enable_dlq       = true
  max_receive_count = 2

  tags = {
    Environment = "production"
    Purpose     = "order-processing"
  }
}
```

## Dead Letter Queue

DLQ captures messages that fail processing after `max_receive_count` attempts:

```hcl
enable_dlq                      = true
max_receive_count               = 3
dlq_message_retention_seconds   = 1209600  # 14 days
```

## Long Polling

Enable long polling to reduce empty receives and API costs:

```hcl
receive_wait_time_seconds = 20  # 1-20 seconds
```

## Visibility Timeout

Set visibility timeout based on processing time:

```hcl
visibility_timeout_seconds = 300  # 5 minutes
```

Messages remain invisible to other consumers during processing.

## FIFO Queues

FIFO queues guarantee:
- Exactly-once processing
- Strict message ordering
- 300 TPS per message group (or 3000 TPS with batching)

Use message groups for parallel processing within ordering constraints.

## Encryption

All queues are encrypted by default using AWS managed keys:

```hcl
enable_encryption = true
kms_master_key_id = "alias/aws/sqs"
```

Use custom KMS keys for additional control.

## Monitoring

CloudWatch alarms for:
- Queue depth threshold
- DLQ message presence

Configure alarm actions:

```hcl
enable_queue_depth_alarm = true
queue_depth_alarm_threshold = 1000
alarm_actions = [module.sns.topic_arn]
```

## Cost

- Standard Queue: $0.40 per million requests
- FIFO Queue: $0.50 per million requests
- Data transfer: Standard AWS rates
- KMS encryption: Additional KMS API charges
