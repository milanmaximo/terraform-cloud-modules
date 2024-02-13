variable "web_acl_name" { type = string }
variable "scope" { type = string; default = "REGIONAL" }
variable "default_action" { type = string; default = "allow" }
variable "enable_aws_managed_rules" { type = bool; default = true }
variable "rate_limit" { type = number; default = 2000 }
variable "blocked_ips" { type = list(string); default = [] }
variable "blocked_countries" { type = list(string); default = [] }
variable "enable_logging" { type = bool; default = false }
variable "log_destination_arn" { type = string; default = "" }
variable "redacted_fields" { type = list(string); default = [] }
variable "resource_arn" { type = string; default = "" }
variable "tags" { type = map(string); default = {} }
