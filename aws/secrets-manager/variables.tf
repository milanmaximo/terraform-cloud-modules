variable "secret_name" { type = string }
variable "description" { type = string; default = "" }
variable "kms_key_id" { type = string; default = "" }
variable "recovery_window_in_days" { type = number; default = 30 }

variable "replica_regions" {
  type = list(object({
    region     = string
    kms_key_id = string
  }))
  default = []
}

variable "secret_string" { type = string; default = ""; sensitive = true }
variable "secret_binary" { type = string; default = ""; sensitive = true }

variable "enable_rotation" { type = bool; default = false }
variable "rotation_lambda_arn" { type = string; default = "" }
variable "rotation_days" { type = number; default = 30 }
variable "rotation_duration" { type = string; default = "2h" }
variable "rotation_schedule_expression" { type = string; default = "" }

variable "secret_policy" { type = string; default = "" }

variable "enable_rotation_alarm" { type = bool; default = false }
variable "alarm_actions" { type = list(string); default = [] }

variable "tags" { type = map(string); default = {} }
