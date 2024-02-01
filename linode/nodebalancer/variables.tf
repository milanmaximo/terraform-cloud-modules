variable "nodebalancer_label" { type = string }
variable "region" { type = string }
variable "client_conn_throttle" { type = number; default = 0 }
variable "tags" { type = list(string); default = [] }

variable "configs" {
  type = list(object({
    port           = number
    protocol       = string
    algorithm      = string
    stickiness     = string
    check          = string
    check_interval = number
    check_timeout  = number
    check_attempts = number
    check_path     = string
    check_body     = string
    ssl_cert       = string
    ssl_key        = string
    cipher_suite   = string
  }))
  default = [{
    port           = 80
    protocol       = "http"
    algorithm      = "roundrobin"
    stickiness     = "none"
    check          = "connection"
    check_interval = 5
    check_timeout  = 3
    check_attempts = 2
    check_path     = "/"
    check_body     = ""
    ssl_cert       = ""
    ssl_key        = ""
    cipher_suite   = "recommended"
  }]
}

variable "nodes" {
  type = list(object({
    config_index = number
    label        = string
    address      = string
    weight       = number
    mode         = string
  }))
  default = []
}
