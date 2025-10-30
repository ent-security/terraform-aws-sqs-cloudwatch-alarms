# Terraform AWS SQS CloudWatch Alarms

A Terraform module that creates CloudWatch alarms for monitoring AWS SQS queues with SNS notifications.

## Features

- **Comprehensive SQS Monitoring**: Creates CloudWatch alarms for key SQS metrics
- **SNS Integration**: Automatically creates and configures an SNS topic for alarm notifications
- **Email Notifications**: Optional email subscription for alarm notifications
- **Flexible Configuration**: Each alarm can be independently enabled/disabled via threshold variables
- **Production Ready**: Includes sensible defaults for common scenarios
- **Bi-directional Notifications**: Alerts on both ALARM and OK state changes

## SQS Metrics Monitored

| Metric | Description | Default Threshold | Alarm Condition |
|--------|-------------|-------------------|-----------------|
| ApproximateAgeOfOldestMessage | Age of the oldest message in the queue | 300 seconds (5 min) | > threshold |
| ApproximateNumberOfMessagesVisible | Number of messages available for retrieval | 1000 messages | > threshold |
| ApproximateNumberOfMessagesNotVisible | Number of in-flight messages | 100 messages | > threshold |
| NumberOfMessagesSent | Messages sent to the queue | Disabled (0) | < threshold |
| NumberOfMessagesReceived | Messages received from the queue | Disabled (0) | < threshold |
| NumberOfMessagesDeleted | Messages deleted from the queue | Disabled (0) | < threshold |
| NumberOfEmptyReceives | ReceiveMessage API calls that returned no messages | Disabled (0) | > threshold |
| ApproximateNumberOfMessagesDelayed | Messages delayed and not immediately available | Disabled (0) | > threshold |
| SentMessageSize | Average size of messages sent to the queue | Disabled (0) | > threshold |

## Usage

### Basic Example

```hcl
module "sqs_alarms" {
  source = "./terraform-aws-sqs-cloudwatch-alarms"

  queue_name         = "my-queue"
  notification_email = "ops-team@example.com"

  tags = {
    Environment = "production"
    Service     = "messaging"
  }
}
```

### Advanced Example with Custom Thresholds

```hcl
module "sqs_alarms" {
  source = "./terraform-aws-sqs-cloudwatch-alarms"

  queue_name       = "critical-queue"
  sns_topic_name   = "critical-sqs-alarms"
  notification_email = "critical-alerts@example.com"

  # Evaluation settings
  period             = 300  # 5 minutes
  evaluation_periods = 2    # Alert after 2 consecutive periods

  # Custom thresholds
  age_of_oldest_message_threshold = 600     # 10 minutes
  messages_visible_threshold      = 5000    # 5000 messages
  messages_not_visible_threshold  = 200     # 200 in-flight messages
  messages_received_threshold     = 10      # Alert if < 10 messages received
  empty_receives_threshold        = 100     # Alert if > 100 empty receives

  # Disable certain alarms
  messages_sent_threshold    = 0  # Disabled
  messages_delayed_threshold = 0  # Disabled

  tags = {
    Environment = "production"
    Service     = "critical-messaging"
    Team        = "platform"
  }
}
```

### Dead Letter Queue (DLQ) Monitoring

```hcl
module "dlq_alarms" {
  source = "./terraform-aws-sqs-cloudwatch-alarms"

  queue_name         = "my-queue-dlq"
  notification_email = "ops-team@example.com"

  # Alert immediately on any messages in DLQ
  messages_visible_threshold = 1
  age_of_oldest_message_threshold = 60  # 1 minute

  # Disable other alarms
  messages_not_visible_threshold = 0
  empty_receives_threshold       = 0

  tags = {
    Environment = "production"
    QueueType   = "DLQ"
  }
}
```

## Email Subscription

When you provide a `notification_email`, AWS will send a confirmation email to that address. You must click the confirmation link in the email to start receiving alarm notifications.

To disable email notifications, set `notification_email = ""` or omit the variable entirely.

## Disabling Alarms

To disable any alarm, set its threshold variable to `0`:

```hcl
module "sqs_alarms" {
  source = "./terraform-aws-sqs-cloudwatch-alarms"

  queue_name = "my-queue"

  # Disable specific alarms
  messages_sent_threshold         = 0
  messages_received_threshold     = 0
  empty_receives_threshold        = 0
  messages_delayed_threshold      = 0
  sent_message_size_threshold     = 0
}
```

## Outputs

The module provides the following outputs:

- `sns_topic_arn` - The ARN of the SNS topic for integrating with other services
- `sns_topic_name` - The name of the SNS topic
- `alarm_ids` - List of all CloudWatch alarm IDs created by the module

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 4.0 |

## Resources

This module creates the following resources:

- `aws_sns_topic` - SNS topic for alarm notifications
- `aws_sns_topic_policy` - IAM policy for the SNS topic
- `aws_sns_topic_subscription` - Optional email subscription
- `aws_cloudwatch_metric_alarm` - CloudWatch alarms (up to 9 alarms)

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| queue_name | The name of the SQS queue to monitor | `string` | n/a | yes |
| age_of_oldest_message_threshold | The maximum age (in seconds) of the oldest message in the queue before triggering an alarm. Set to 0 to disable this alarm. | `number` | `300` | no |
| empty_receives_threshold | The maximum number of empty receives during the period before triggering an alarm. Set to 0 to disable this alarm. | `number` | `0` | no |
| evaluation_periods | The number of periods over which data is compared to the specified threshold | `number` | `2` | no |
| messages_delayed_threshold | The maximum number of delayed messages in the queue before triggering an alarm. Set to 0 to disable this alarm. | `number` | `0` | no |
| messages_deleted_threshold | The minimum number of messages deleted from the queue during the period before triggering an alarm. Set to 0 to disable this alarm. | `number` | `0` | no |
| messages_not_visible_threshold | The maximum number of not visible (in-flight) messages in the queue before triggering an alarm. Set to 0 to disable this alarm. | `number` | `100` | no |
| messages_received_threshold | The minimum number of messages received from the queue during the period before triggering an alarm. Set to 0 to disable this alarm. | `number` | `0` | no |
| messages_sent_threshold | The minimum number of messages sent to the queue during the period before triggering an alarm. Set to 0 to disable this alarm. | `number` | `0` | no |
| messages_visible_threshold | The maximum number of visible messages in the queue before triggering an alarm. Set to 0 to disable this alarm. | `number` | `1000` | no |
| notification_email | Email address to receive alarm notifications (leave empty to disable email notifications) | `string` | `""` | no |
| period | The period in seconds over which the specified statistic is applied | `number` | `300` | no |
| sent_message_size_threshold | The maximum average message size (in bytes) before triggering an alarm. Set to 0 to disable this alarm. | `number` | `0` | no |
| sns_topic_name | The name of the SNS topic for CloudWatch alarms | `string` | `"sqs-cloudwatch-alarms"` | no |
| tags | A map of tags to add to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| alarm_ids | List of CloudWatch alarm IDs created |
| sns_topic_arn | The ARN of the SNS topic for SQS alarms |
| sns_topic_name | The name of the SNS topic for SQS alarms |
<!-- END_TF_DOCS -->

## License

MIT

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
