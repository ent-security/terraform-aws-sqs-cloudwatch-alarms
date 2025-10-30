# SNS Topic for SQS Alarms
resource "aws_sns_topic" "sqs_alarms" {
  name = var.sns_topic_name
  tags = var.tags
}

# IAM Policy Document for SNS Topic
data "aws_iam_policy_document" "sns_topic_policy" {
  statement {
    sid    = "AllowCloudWatchToPublish"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    actions = [
      "SNS:Publish",
    ]

    resources = [
      aws_sns_topic.sqs_alarms.arn,
    ]
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = [
      "SNS:GetTopicAttributes",
      "SNS:SetTopicAttributes",
      "SNS:AddPermission",
      "SNS:RemovePermission",
      "SNS:DeleteTopic",
      "SNS:Subscribe",
      "SNS:ListSubscriptionsByTopic",
      "SNS:Publish",
    ]

    resources = [
      aws_sns_topic.sqs_alarms.arn,
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

# Current AWS Account
data "aws_caller_identity" "current" {}

# Attach Policy to SNS Topic
resource "aws_sns_topic_policy" "sqs_alarms" {
  arn    = aws_sns_topic.sqs_alarms.arn
  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

# Optional Email Subscription
resource "aws_sns_topic_subscription" "email_subscription" {
  count     = var.notification_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.sqs_alarms.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# CloudWatch Alarm: Age of Oldest Message
resource "aws_cloudwatch_metric_alarm" "age_of_oldest_message_high" {
  count               = var.age_of_oldest_message_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-age-of-oldest-message-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "ApproximateAgeOfOldestMessage"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Maximum"
  threshold           = var.age_of_oldest_message_threshold
  alarm_description   = "SQS age of oldest message is too high"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Approximate Number of Messages Visible
resource "aws_cloudwatch_metric_alarm" "messages_visible_high" {
  count               = var.messages_visible_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-messages-visible-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Average"
  threshold           = var.messages_visible_threshold
  alarm_description   = "SQS visible messages count is too high"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Approximate Number of Messages Not Visible
resource "aws_cloudwatch_metric_alarm" "messages_not_visible_high" {
  count               = var.messages_not_visible_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-messages-not-visible-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "ApproximateNumberOfMessagesNotVisible"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Average"
  threshold           = var.messages_not_visible_threshold
  alarm_description   = "SQS not visible messages count is too high"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Number of Messages Sent
resource "aws_cloudwatch_metric_alarm" "messages_sent_low" {
  count               = var.messages_sent_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-messages-sent-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "NumberOfMessagesSent"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Sum"
  threshold           = var.messages_sent_threshold
  alarm_description   = "SQS messages sent is too low"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Number of Messages Received
resource "aws_cloudwatch_metric_alarm" "messages_received_low" {
  count               = var.messages_received_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-messages-received-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "NumberOfMessagesReceived"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Sum"
  threshold           = var.messages_received_threshold
  alarm_description   = "SQS messages received is too low"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Number of Messages Deleted
resource "aws_cloudwatch_metric_alarm" "messages_deleted_low" {
  count               = var.messages_deleted_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-messages-deleted-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "NumberOfMessagesDeleted"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Sum"
  threshold           = var.messages_deleted_threshold
  alarm_description   = "SQS messages deleted is too low"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Number of Empty Receives
resource "aws_cloudwatch_metric_alarm" "empty_receives_high" {
  count               = var.empty_receives_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-empty-receives-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "NumberOfEmptyReceives"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Sum"
  threshold           = var.empty_receives_threshold
  alarm_description   = "SQS empty receives count is too high"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Approximate Number of Messages Delayed
resource "aws_cloudwatch_metric_alarm" "messages_delayed_high" {
  count               = var.messages_delayed_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-messages-delayed-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "ApproximateNumberOfMessagesDelayed"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Average"
  threshold           = var.messages_delayed_threshold
  alarm_description   = "SQS delayed messages count is too high"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}

# CloudWatch Alarm: Sent Message Size (average)
resource "aws_cloudwatch_metric_alarm" "sent_message_size_high" {
  count               = var.sent_message_size_threshold > 0 ? 1 : 0
  alarm_name          = "${var.queue_name}-sent-message-size-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "SentMessageSize"
  namespace           = "AWS/SQS"
  period              = var.period
  statistic           = "Average"
  threshold           = var.sent_message_size_threshold
  alarm_description   = "SQS sent message size is too high"
  alarm_actions       = [aws_sns_topic.sqs_alarms.arn]
  ok_actions          = [aws_sns_topic.sqs_alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = var.queue_name
  }

  tags = var.tags
}
