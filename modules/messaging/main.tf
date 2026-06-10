###############################################################################
# Messaging Module - SQS Queues with Dead Letter Queue
# Provides reliable message processing with DLQ for failed messages
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ------------------------------------------------------------------------------
# Local values
# ------------------------------------------------------------------------------
locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "messaging"
  })
}

# ------------------------------------------------------------------------------
# SQS Dead Letter Queue
# Messages that fail processing after maxReceiveCount attempts land here.
# 14-day retention gives the team time to investigate failures.
# ------------------------------------------------------------------------------
resource "aws_sqs_queue" "dlq" {
  name = "${var.name_prefix}-dlq"

  # 14 days – maximum retention for investigation of failed messages
  message_retention_seconds = 1209600

  # Long polling – reduces empty receives and cost
  receive_wait_time_seconds = 20

  # Server-side encryption using SQS-managed keys
  sqs_managed_sse_enabled = true

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-dlq"
  })
}

# ------------------------------------------------------------------------------
# SQS Main Queue
# Primary queue for application message processing.
# visibility_timeout must exceed the maximum expected processing time.
# ------------------------------------------------------------------------------
resource "aws_sqs_queue" "main" {
  name = "${var.name_prefix}-queue"

  # 5 minutes – must exceed the maximum processing time of consumers
  visibility_timeout_seconds = 300

  # 4 days – standard retention before messages expire
  message_retention_seconds = 345600

  # Long polling – wait up to 20s for messages to arrive
  receive_wait_time_seconds = 20

  # No delivery delay
  delay_seconds = 0

  # 256 KB – maximum SQS message size
  max_message_size = 262144

  # Server-side encryption using SQS-managed keys
  sqs_managed_sse_enabled = true

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-queue"
  })
}

# ------------------------------------------------------------------------------
# Redrive Policy – routes failed messages from main queue to DLQ
# After 3 failed receive attempts, the message moves to the DLQ.
# ------------------------------------------------------------------------------
resource "aws_sqs_queue_redrive_policy" "main" {
  queue_url = aws_sqs_queue.main.url

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 3
  })
}

# ------------------------------------------------------------------------------
# Redrive Allow Policy on DLQ – restricts which queues can use this DLQ
# Only the main queue is allowed to send failed messages here.
# ------------------------------------------------------------------------------
resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  queue_url = aws_sqs_queue.dlq.url

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.main.arn]
  })
}

# ------------------------------------------------------------------------------
# SQS Queue Policy – grants ECS task role access to the main queue
# Only created when an ECS task role ARN is provided.
# ------------------------------------------------------------------------------
data "aws_iam_policy_document" "main_queue_policy" {
  count = var.ecs_task_role_arn != "" ? 1 : 0

  statement {
    sid    = "AllowECSTaskAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [var.ecs_task_role_arn]
    }

    actions = [
      "sqs:SendMessage",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:GetQueueUrl",
    ]

    resources = [aws_sqs_queue.main.arn]
  }
}

resource "aws_sqs_queue_policy" "main" {
  count = var.ecs_task_role_arn != "" ? 1 : 0

  queue_url = aws_sqs_queue.main.url
  policy    = data.aws_iam_policy_document.main_queue_policy[0].json
}

# ------------------------------------------------------------------------------
# SQS Queue Policy – grants ECS task role read access to the DLQ
# Enables monitoring and manual reprocessing of failed messages.
# ------------------------------------------------------------------------------
data "aws_iam_policy_document" "dlq_policy" {
  count = var.ecs_task_role_arn != "" ? 1 : 0

  statement {
    sid    = "AllowECSTaskDLQAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [var.ecs_task_role_arn]
    }

    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:GetQueueUrl",
    ]

    resources = [aws_sqs_queue.dlq.arn]
  }
}

resource "aws_sqs_queue_policy" "dlq" {
  count = var.ecs_task_role_arn != "" ? 1 : 0

  queue_url = aws_sqs_queue.dlq.url
  policy    = data.aws_iam_policy_document.dlq_policy[0].json
}
