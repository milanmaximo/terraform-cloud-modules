output "key_id" { value = aws_kms_key.main.key_id }
output "key_arn" { value = aws_kms_key.main.arn }
output "alias_name" { value = var.alias_name != "" ? aws_kms_alias.main[0].name : null }
output "alias_arn" { value = var.alias_name != "" ? aws_kms_alias.main[0].arn : null }
