terraform {
  required_version = ">= 1.7.0"
  required_providers {
    linode = {
      source  = "linode/linode"
      version = "~> 2.9"
    }
  }
}

resource "linode_nodebalancer" "main" {
  label  = var.nodebalancer_label
  region = var.region
  tags   = var.tags

  client_conn_throttle = var.client_conn_throttle
}

resource "linode_nodebalancer_config" "main" {
  count = length(var.configs)

  nodebalancer_id = linode_nodebalancer.main.id
  port            = var.configs[count.index].port
  protocol        = var.configs[count.index].protocol
  algorithm       = var.configs[count.index].algorithm
  stickiness      = var.configs[count.index].stickiness
  check           = var.configs[count.index].check
  check_interval  = var.configs[count.index].check_interval
  check_timeout   = var.configs[count.index].check_timeout
  check_attempts  = var.configs[count.index].check_attempts
  check_path      = var.configs[count.index].check_path
  check_body      = var.configs[count.index].check_body

  dynamic "ssl_cert" {
    for_each = var.configs[count.index].ssl_cert != "" ? [1] : []
    content {
      certificate = var.configs[count.index].ssl_cert
      private_key = var.configs[count.index].ssl_key
    }
  }

  cipher_suite = var.configs[count.index].cipher_suite
}

resource "linode_nodebalancer_node" "main" {
  count = length(var.nodes)

  nodebalancer_id = linode_nodebalancer.main.id
  config_id       = linode_nodebalancer_config.main[var.nodes[count.index].config_index].id
  label           = var.nodes[count.index].label
  address         = var.nodes[count.index].address
  weight          = var.nodes[count.index].weight
  mode            = var.nodes[count.index].mode
}
