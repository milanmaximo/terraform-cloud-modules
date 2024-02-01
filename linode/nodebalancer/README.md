# Linode NodeBalancer Module

Load balancing for Linode instances with health checks and SSL support.

## Features

- HTTP/HTTPS/TCP load balancing
- Multiple balancing algorithms
- Active health checks
- SSL/TLS termination
- Session stickiness
- Backend node management

## Usage

```hcl
module "nodebalancer" {
  source = "../../linode/nodebalancer"

  nodebalancer_label = "production-lb"
  region             = "us-east"

  configs = [
    {
      port           = 443
      protocol       = "https"
      algorithm      = "roundrobin"
      stickiness     = "table"
      check          = "http"
      check_interval = 5
      check_timeout  = 3
      check_attempts = 2
      check_path     = "/health"
      check_body     = "OK"
      ssl_cert       = file("cert.pem")
      ssl_key        = file("key.pem")
      cipher_suite   = "recommended"
    },
    {
      port           = 80
      protocol       = "http"
      algorithm      = "roundrobin"
      stickiness     = "none"
      check          = "http"
      check_interval = 5
      check_timeout  = 3
      check_attempts = 2
      check_path     = "/health"
      check_body     = ""
      ssl_cert       = ""
      ssl_key        = ""
      cipher_suite   = "recommended"
    }
  ]

  nodes = [
    {
      config_index = 0
      label        = "web-1"
      address      = "192.168.1.10:443"
      weight       = 100
      mode         = "accept"
    },
    {
      config_index = 0
      label        = "web-2"
      address      = "192.168.1.11:443"
      weight       = 100
      mode         = "accept"
    }
  ]

  tags = ["production", "web"]
}
```

## Algorithms

- `roundrobin` - Distribute requests evenly
- `leastconn` - Send to node with fewest connections
- `source` - Same source IP goes to same node
