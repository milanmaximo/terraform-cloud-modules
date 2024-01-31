variable "instance_label" { type = string }
variable "instance_count" { type = number; default = 1 }
variable "instance_type" { type = string; default = "g6-nanode-1" }
variable "image" { type = string; default = "linode/ubuntu22.04" }
variable "region" { type = string }
variable "ssh_keys" { type = list(string) }
variable "root_password" { type = string; sensitive = true }
variable "enable_private_ip" { type = bool; default = false }
variable "enable_backups" { type = bool; default = false }
variable "enable_firewall" { type = bool; default = true }
variable "vlan_id" { type = string; default = "" }
variable "vlan_label" { type = string; default = "" }
variable "vlan_ipam_address" { type = string; default = "" }
variable "volume_size" { type = number; default = 0 }
variable "tags" { type = list(string); default = [] }

variable "firewall_inbound_rules" {
  type = list(object({
    label    = string
    action   = string
    protocol = string
    ports    = string
    ipv4     = list(string)
    ipv6     = list(string)
  }))
  default = [
    {
      label    = "allow-ssh"
      action   = "ACCEPT"
      protocol = "TCP"
      ports    = "22"
      ipv4     = ["0.0.0.0/0"]
      ipv6     = ["::/0"]
    }
  ]
}
