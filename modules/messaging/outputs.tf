###############################################################################
# Messaging Module - Outputs
###############################################################################

# --- Main Queue ---

output "queue_id" {
  description = "The URL (ID) of the main SQS queue"
  value       = aws_sqs_queue.main.id
}

output "queue_arn" {
  description = "The ARN of the main SQS queue"
  value       = aws_sqs_queue.main.arn
}

output "queue_url" {
  description = "The URL of the main SQS queue"
  value       = aws_sqs_queue.main.url
}

# --- Dead Letter Queue ---

output "dlq_id" {
  description = "The URL (ID) of the dead letter queue"
  value       = aws_sqs_queue.dlq.id
}

output "dlq_arn" {
  description = "The ARN of the dead letter queue"
  value       = aws_sqs_queue.dlq.arn
}

output "dlq_url" {
  description = "The URL of the dead letter queue"
  value       = aws_sqs_queue.dlq.url
}
