output "web_acl_id" { value = aws_wafv2_web_acl.main.id }
output "web_acl_arn" { value = aws_wafv2_web_acl.main.arn }
output "web_acl_capacity" { value = aws_wafv2_web_acl.main.capacity }
output "ip_set_arn" { value = length(var.blocked_ips) > 0 ? aws_wafv2_ip_set.blocked[0].arn : null }
