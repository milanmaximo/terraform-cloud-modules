variable "distribution_name" { type = string }
variable "origin_domain_name" { type = string }
variable "aliases" { type = list(string); default = [] }
variable "default_root_object" { type = string; default = "index.html" }
variable "comment" { type = string; default = "" }
variable "is_ipv6_enabled" { type = bool; default = true }
variable "price_class" { type = string; default = "PriceClass_100" }
variable "acm_certificate_arn" { type = string; default = null }
variable "tags" { type = map(string); default = {} }
