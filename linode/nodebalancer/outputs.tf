output "nodebalancer_id" { value = linode_nodebalancer.main.id }
output "ipv4" { value = linode_nodebalancer.main.ipv4 }
output "ipv6" { value = linode_nodebalancer.main.ipv6 }
output "hostname" { value = linode_nodebalancer.main.hostname }
output "config_ids" { value = [for config in linode_nodebalancer_config.main : config.id] }
output "node_ids" { value = [for node in linode_nodebalancer_node.main : node.id] }
