variable "domain_name" {
  description = "Domain name for the hosted zone"
  type        = string
}

variable "private_zone" {
  description = "Whether this is a private hosted zone"
  type        = bool
  default     = false
}

variable "vpcs" {
  description = "VPC IDs for private hosted zone"
  type        = list(string)
  default     = []
}

variable "records" {
  description = "Map of DNS records"
  type = map(object({
    name    = string
    type    = string
    ttl     = number
    records = list(string)
  }))
  default = {}
}

variable "alias_records" {
  description = "Map of alias records"
  type = map(object({
    name                   = string
    type                   = string
    alias_name             = string
    alias_zone_id          = string
    evaluate_target_health = bool
  }))
  default = {}
}

variable "health_checks" {
  description = "Map of health checks"
  type = map(object({
    fqdn              = string
    port              = number
    type              = string
    resource_path     = string
    failure_threshold = number
    request_interval  = number
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
