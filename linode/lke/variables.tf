variable "cluster_name" { type = string }
variable "k8s_version" { type = string; default = "1.29" }
variable "region" { type = string }
variable "node_pools" {
  type = list(object({
    type  = string
    count = number
  }))
}
variable "tags" { type = list(string); default = [] }
