variable "cluster_name" { type = string }
variable "service_name" { type = string }
variable "task_family" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "task_cpu" { type = string; default = "256" }
variable "task_memory" { type = string; default = "512" }
variable "container_definitions" { type = string }
variable "container_name" { type = string }
variable "container_port" { type = number }
variable "desired_count" { type = number; default = 2 }
variable "enable_container_insights" { type = bool; default = true }
variable "enable_execute_command" { type = bool; default = false }
variable "enable_autoscaling" { type = bool; default = true }
variable "min_capacity" { type = number; default = 2 }
variable "max_capacity" { type = number; default = 10 }
variable "cpu_target_value" { type = number; default = 70 }
variable "memory_target_value" { type = number; default = 80 }
variable "fargate_weight" { type = number; default = 1 }
variable "fargate_spot_weight" { type = number; default = 4 }
variable "cpu_architecture" { type = string; default = "X86_64" }
variable "assign_public_ip" { type = bool; default = false }
variable "target_group_arn" { type = string; default = "" }
variable "allowed_cidr_blocks" { type = list(string); default = ["10.0.0.0/8"] }
variable "log_retention_days" { type = number; default = 7 }
variable "tags" { type = map(string); default = {} }
