output "topic_arn" { value = aws_sns_topic.main.arn }
output "topic_id" { value = aws_sns_topic.main.id }
output "topic_name" { value = aws_sns_topic.main.name }
output "subscription_arns" {
  value = concat(
    [for sub in aws_sns_topic_subscription.email : sub.arn],
    [for sub in aws_sns_topic_subscription.sms : sub.arn],
    [for sub in aws_sns_topic_subscription.sqs : sub.arn],
    [for sub in aws_sns_topic_subscription.lambda : sub.arn],
    [for sub in aws_sns_topic_subscription.https : sub.arn]
  )
}
