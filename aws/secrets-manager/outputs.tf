output "secret_id" { value = aws_secretsmanager_secret.main.id }
output "secret_arn" { value = aws_secretsmanager_secret.main.arn }
output "secret_version_id" { value = var.secret_string != "" || var.secret_binary != "" ? aws_secretsmanager_secret_version.main[0].version_id : null }
output "secret_name" { value = aws_secretsmanager_secret.main.name }
