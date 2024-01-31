terraform {
  required_version = ">= 1.7.0"
  required_providers {
    linode = {
      source  = "linode/linode"
      version = "~> 2.9"
    }
  }
}

resource "linode_instance" "main" {
  count = var.instance_count

  label           = "${var.instance_label}-${count.index + 1}"
  image           = var.image
  region          = var.region
  type            = var.instance_type
  authorized_keys = var.ssh_keys
  root_pass       = var.root_password
  tags            = var.tags

  private_ip       = var.enable_private_ip
  backups_enabled  = var.enable_backups
  watchdog_enabled = true

  dynamic "interface" {
    for_each = var.vlan_id != "" ? [1] : []
    content {
      purpose = "vlan"
      label   = var.vlan_label
      ipam_address = var.vlan_ipam_address
    }
  }
}

resource "linode_firewall" "main" {
  count = var.enable_firewall ? 1 : 0

  label = "${var.instance_label}-firewall"
  tags  = var.tags

  inbound_policy = "DROP"
  outbound_policy = "ACCEPT"

  dynamic "inbound" {
    for_each = var.firewall_inbound_rules
    content {
      label    = inbound.value.label
      action   = inbound.value.action
      protocol = inbound.value.protocol
      ports    = inbound.value.ports
      ipv4     = inbound.value.ipv4
      ipv6     = inbound.value.ipv6
    }
  }

  linodes = [for instance in linode_instance.main : instance.id]
}

resource "linode_volume" "main" {
  count = var.volume_size > 0 ? var.instance_count : 0

  label  = "${var.instance_label}-volume-${count.index + 1}"
  region = var.region
  size   = var.volume_size
  tags   = var.tags

  linode_id = linode_instance.main[count.index].id
}
