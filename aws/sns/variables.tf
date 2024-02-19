variable "topic_name" { type = string }
variable "display_name" { type = string; default = "" }
variable "delivery_policy" { type = string; default = "" }
variable "topic_policy" { type = string; default = "" }
variable "fifo_topic" { type = bool; default = false }
variable "content_based_deduplication" { type = bool; default = false }
variable "enable_encryption" { type = bool; default = true }
variable "kms_master_key_id" { type = string; default = "alias/aws/sns" }

variable "email_addresses" { type = list(string); default = [] }
variable "sms_numbers" { type = list(string); default = [] }
variable "sqs_queue_arns" { type = list(string); default = [] }
variable "lambda_function_arns" { type = list(string); default = [] }
variable "https_endpoints" { type = list(string); default = [] }

variable "sqs_raw_message_delivery" { type = bool; default = false }
variable "https_raw_message_delivery" { type = bool; default = false }

variable "enable_dlq_alarm" { type = bool; default = false }
variable "dlq_alarm_threshold" { type = number; default = 1 }
variable "dlq_alarm_actions" { type = list(string); default = [] }

variable "tags" { type = map(string); default = {} }
