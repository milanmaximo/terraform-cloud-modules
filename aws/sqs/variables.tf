variable "queue_name" { type = string }
variable "fifo_queue" { type = bool; default = false }
variable "content_based_deduplication" { type = bool; default = false }
variable "deduplication_scope" { type = string; default = "queue" }
variable "fifo_throughput_limit" { type = string; default = "perQueue" }

variable "delay_seconds" { type = number; default = 0 }
variable "max_message_size" { type = number; default = 262144 }
variable "message_retention_seconds" { type = number; default = 345600 }
variable "receive_wait_time_seconds" { type = number; default = 0 }
variable "visibility_timeout_seconds" { type = number; default = 30 }

variable "enable_encryption" { type = bool; default = true }
variable "kms_master_key_id" { type = string; default = "alias/aws/sqs" }
variable "kms_data_key_reuse_period_seconds" { type = number; default = 300 }

variable "enable_dlq" { type = bool; default = true }
variable "max_receive_count" { type = number; default = 3 }
variable "dlq_message_retention_seconds" { type = number; default = 1209600 }

variable "queue_policy" { type = string; default = "" }

variable "enable_queue_depth_alarm" { type = bool; default = false }
variable "queue_depth_alarm_threshold" { type = number; default = 1000 }
variable "queue_depth_alarm_period" { type = number; default = 300 }
variable "queue_depth_alarm_evaluation_periods" { type = number; default = 2 }

variable "enable_dlq_alarm" { type = bool; default = false }
variable "dlq_alarm_threshold" { type = number; default = 1 }

variable "alarm_actions" { type = list(string); default = [] }
variable "tags" { type = map(string); default = {} }
