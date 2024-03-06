variable "repository_name" { type = string }
variable "image_tag_mutability" { type = string; default = "IMMUTABLE" }
variable "scan_on_push" { type = bool; default = true }
variable "encryption_type" { type = string; default = "KMS" }
variable "kms_key_arn" { type = string; default = "" }

variable "lifecycle_policy" { type = string; default = "" }
variable "repository_policy" { type = string; default = "" }

variable "replication_destinations" {
  type = list(object({
    region      = string
    registry_id = string
  }))
  default = []
}

variable "enable_scan_findings_alarm" { type = bool; default = false }
variable "scan_findings_threshold" { type = number; default = 0 }
variable "alarm_actions" { type = list(string); default = [] }

variable "tags" { type = map(string); default = {} }
