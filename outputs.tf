output "sns_topic_arn" {
  description = "The ARN of the SNS topic for SQS alarms"
  value       = aws_sns_topic.sqs_alarms.arn
}

output "sns_topic_name" {
  description = "The name of the SNS topic for SQS alarms"
  value       = aws_sns_topic.sqs_alarms.name
}

output "alarm_ids" {
  description = "List of CloudWatch alarm IDs created"
  value = concat(
    aws_cloudwatch_metric_alarm.age_of_oldest_message_high[*].id,
    aws_cloudwatch_metric_alarm.messages_visible_high[*].id,
    aws_cloudwatch_metric_alarm.messages_not_visible_high[*].id,
    aws_cloudwatch_metric_alarm.messages_sent_low[*].id,
    aws_cloudwatch_metric_alarm.messages_received_low[*].id,
    aws_cloudwatch_metric_alarm.messages_deleted_low[*].id,
    aws_cloudwatch_metric_alarm.empty_receives_high[*].id,
    aws_cloudwatch_metric_alarm.messages_delayed_high[*].id,
    aws_cloudwatch_metric_alarm.sent_message_size_high[*].id
  )
}
