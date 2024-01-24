variable "cluster_id" { type = string }
variable "description" { type = string }
variable "engine_version" { type = string; default = "7.1" }
variable "node_type" { type = string; default = "cache.t4g.micro" }
variable "num_cache_nodes" { type = number; default = 2 }
variable "parameter_group_name" { type = string; default = "default.redis7" }
variable "port" { type = number; default = 6379 }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "allowed_cidr_blocks" { type = list(string) }
variable "at_rest_encryption_enabled" { type = bool; default = true }
variable "transit_encryption_enabled" { type = bool; default = true }
variable "automatic_failover_enabled" { type = bool; default = true }
variable "multi_az_enabled" { type = bool; default = true }
variable "snapshot_retention_limit" { type = number; default = 7 }
variable "snapshot_window" { type = string; default = "03:00-04:00" }
variable "maintenance_window" { type = string; default = "sun:04:00-sun:05:00" }
variable "tags" { type = map(string); default = {} }
