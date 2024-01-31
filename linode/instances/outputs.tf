output "instance_ids" { value = [for instance in linode_instance.main : instance.id] }
output "instance_ips" { value = [for instance in linode_instance.main : instance.ip_address] }
output "private_ips" { value = [for instance in linode_instance.main : instance.private_ip_address] }
output "firewall_id" { value = var.enable_firewall ? linode_firewall.main[0].id : null }
output "volume_ids" { value = [for volume in linode_volume.main : volume.id] }
