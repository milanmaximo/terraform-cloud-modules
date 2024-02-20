output "queue_id" { value = aws_sqs_queue.main.id }
output "queue_arn" { value = aws_sqs_queue.main.arn }
output "queue_url" { value = aws_sqs_queue.main.url }
output "queue_name" { value = aws_sqs_queue.main.name }
output "dlq_id" { value = var.enable_dlq ? aws_sqs_queue.dlq[0].id : null }
output "dlq_arn" { value = var.enable_dlq ? aws_sqs_queue.dlq[0].arn : null }
output "dlq_url" { value = var.enable_dlq ? aws_sqs_queue.dlq[0].url : null }
