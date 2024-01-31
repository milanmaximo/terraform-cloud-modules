# Linode Instances Module

Deploy Linode compute instances with firewall and volume support.

## Features

- Multiple instance deployment
- Cloud Firewall integration
- Block Storage volumes
- Private networking and VLAN support
- Automated backups
- SSH key management

## Usage

```hcl
module "web_servers" {
  source = "../../linode/instances"

  instance_label = "web-server"
  instance_count = 3
  instance_type  = "g6-standard-2"
  image          = "linode/ubuntu22.04"
  region         = "us-east"

  ssh_keys      = ["ssh-rsa AAAA..."]
  root_password = var.root_password

  enable_private_ip = true
  enable_backups    = true
  volume_size       = 50

  firewall_inbound_rules = [
    {
      label    = "allow-ssh"
      action   = "ACCEPT"
      protocol = "TCP"
      ports    = "22"
      ipv4     = ["0.0.0.0/0"]
      ipv6     = ["::/0"]
    },
    {
      label    = "allow-http"
      action   = "ACCEPT"
      protocol = "TCP"
      ports    = "80"
      ipv4     = ["0.0.0.0/0"]
      ipv6     = ["::/0"]
    },
    {
      label    = "allow-https"
      action   = "ACCEPT"
      protocol = "TCP"
      ports    = "443"
      ipv4     = ["0.0.0.0/0"]
      ipv6     = ["::/0"]
    }
  ]

  tags = ["production", "web"]
}
```

## VLAN Configuration

```hcl
module "app_servers" {
  source = "../../linode/instances"

  instance_label = "app-server"
  instance_count = 2
  region         = "us-east"

  vlan_id          = "internal"
  vlan_label       = "app-network"
  vlan_ipam_address = "10.0.1.0/24"

  # ... other configuration
}
```
