variable "description" { type = string }
variable "alias_name" { type = string; default = "" }
variable "key_usage" { type = string; default = "ENCRYPT_DECRYPT" }
variable "customer_master_key_spec" { type = string; default = "SYMMETRIC_DEFAULT" }
variable "deletion_window_in_days" { type = number; default = 30 }
variable "is_enabled" { type = bool; default = true }
variable "enable_key_rotation" { type = bool; default = true }
variable "multi_region" { type = bool; default = false }

variable "key_policy" { type = string; default = "" }
variable "key_administrators" { type = list(string); default = [] }
variable "key_users" { type = list(string); default = [] }
variable "key_service_users" { type = list(string); default = [] }

variable "grants" {
  type = list(object({
    grantee_principal         = string
    operations                = list(string)
    retiring_principal        = string
    encryption_context_equals = map(string)
    encryption_context_subset = map(string)
    grant_creation_tokens     = list(string)
  }))
  default = []
}

variable "enable_key_disabled_alarm" { type = bool; default = false }
variable "alarm_actions" { type = list(string); default = [] }

variable "tags" { type = map(string); default = {} }
