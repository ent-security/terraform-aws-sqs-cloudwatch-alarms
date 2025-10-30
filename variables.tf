variable "queue_name" {
  description = "The name of the SQS queue to monitor"
  type        = string
}

variable "sns_topic_name" {
  description = "The name of the SNS topic for CloudWatch alarms"
  type        = string
  default     = "sqs-cloudwatch-alarms"
}

variable "notification_email" {
  description = "Email address to receive alarm notifications (leave empty to disable email notifications)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "period" {
  description = "The period in seconds over which the specified statistic is applied"
  type        = number
  default     = 300
}

variable "evaluation_periods" {
  description = "The number of periods over which data is compared to the specified threshold"
  type        = number
  default     = 2
}

# Alarm Thresholds

variable "age_of_oldest_message_threshold" {
  description = "The maximum age (in seconds) of the oldest message in the queue before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 300
}

variable "messages_visible_threshold" {
  description = "The maximum number of visible messages in the queue before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 1000
}

variable "messages_not_visible_threshold" {
  description = "The maximum number of not visible (in-flight) messages in the queue before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 100
}

variable "messages_sent_threshold" {
  description = "The minimum number of messages sent to the queue during the period before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 0
}

variable "messages_received_threshold" {
  description = "The minimum number of messages received from the queue during the period before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 0
}

variable "messages_deleted_threshold" {
  description = "The minimum number of messages deleted from the queue during the period before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 0
}

variable "empty_receives_threshold" {
  description = "The maximum number of empty receives during the period before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 0
}

variable "messages_delayed_threshold" {
  description = "The maximum number of delayed messages in the queue before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 0
}

variable "sent_message_size_threshold" {
  description = "The maximum average message size (in bytes) before triggering an alarm. Set to 0 to disable this alarm."
  type        = number
  default     = 0
}
