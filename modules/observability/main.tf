###############################################################################
# Observability Module - CloudWatch Alarms, SNS Alerting & Dashboard
# Comprehensive monitoring for ECS, RDS, ALB, ElastiCache, and SQS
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
    Module      = "observability"
  })

  alarm_actions = [aws_sns_topic.alerts.arn]
}

###############################################################################
# SNS Topic for Alarm Notifications
###############################################################################

resource "aws_sns_topic" "alerts" {
  name              = "${var.name_prefix}-alerts"
  kms_master_key_id = "alias/aws/sns"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-alerts"
  })
}

# Email subscription – only created when an email address is provided.
# Note: The subscription requires manual confirmation via the verification email.
resource "aws_sns_topic_subscription" "email" {
  count = var.alert_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

###############################################################################
# ECS CloudWatch Alarms
###############################################################################

# --- ECS CPU High (>= 85%) ---
# Fires when average CPU exceeds 85% for 2 out of 3 consecutive 1-minute periods.
resource "aws_cloudwatch_metric_alarm" "ecs_cpu_high" {
  alarm_name          = "${var.name_prefix}-ecs-cpu-high"
  alarm_description   = "ECS service CPU utilization >= 85% (2 of 3 datapoints)"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 85
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ecs-cpu-high"
  })
}

# --- ECS Memory High (>= 85%) ---
# Fires when average memory exceeds 85% for 2 out of 3 consecutive 1-minute periods.
resource "aws_cloudwatch_metric_alarm" "ecs_memory_high" {
  alarm_name          = "${var.name_prefix}-ecs-memory-high"
  alarm_description   = "ECS service memory utilization >= 85% (2 of 3 datapoints)"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 85
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ecs-memory-high"
  })
}

# --- ECS Running Task Count Low (< 2) ---
# Fires when fewer than 2 tasks are running, indicating potential availability issues.
resource "aws_cloudwatch_metric_alarm" "ecs_running_tasks_low" {
  alarm_name          = "${var.name_prefix}-ecs-running-tasks-low"
  alarm_description   = "ECS running task count < 2 — potential availability impact"
  comparison_operator = "LessThanThreshold"
  threshold           = 2
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "RunningTaskCount"
  namespace           = "ECS/ContainerInsights"
  period              = 60
  statistic           = "Average"

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ecs-running-tasks-low"
  })
}

###############################################################################
# RDS CloudWatch Alarms
###############################################################################

# --- RDS CPU High (>= 85%) ---
resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  alarm_name          = "${var.name_prefix}-rds-cpu-high"
  alarm_description   = "RDS CPU utilization >= 85% (2 of 3 datapoints)"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 85
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Average"

  dimensions = {
    DBInstanceIdentifier = var.db_instance_id
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-cpu-high"
  })
}

# --- RDS Free Storage Low (< 5 GB) ---
# 5 GB = 5,368,709,120 bytes. Fires when free storage drops below this threshold.
resource "aws_cloudwatch_metric_alarm" "rds_free_storage_low" {
  alarm_name          = "${var.name_prefix}-rds-free-storage-low"
  alarm_description   = "RDS free storage space < 5 GB — risk of running out of disk"
  comparison_operator = "LessThanThreshold"
  threshold           = 5368709120
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Average"

  dimensions = {
    DBInstanceIdentifier = var.db_instance_id
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-free-storage-low"
  })
}

# --- RDS Database Connections High (>= 80) ---
resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  alarm_name          = "${var.name_prefix}-rds-connections-high"
  alarm_description   = "RDS database connections >= 80 — approaching connection limit"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 80
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Average"

  dimensions = {
    DBInstanceIdentifier = var.db_instance_id
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-connections-high"
  })
}

###############################################################################
# ALB CloudWatch Alarms
###############################################################################

# --- ALB 5xx Errors High (> 10 in 5 minutes) ---
# Fires when the sum of 5xx target responses exceeds 10 within a 5-minute window.
resource "aws_cloudwatch_metric_alarm" "alb_5xx_high" {
  alarm_name          = "${var.name_prefix}-alb-5xx-high"
  alarm_description   = "ALB target 5xx error count > 10 in 5 minutes"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 10
  evaluation_periods  = 1
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  alarm_actions            = local.alarm_actions
  ok_actions               = local.alarm_actions
  treat_missing_data       = "notBreaching"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-alb-5xx-high"
  })
}

# --- ALB Target Response Time High (p95 > 400ms) ---
# Fires when the 95th percentile response time exceeds 400 milliseconds.
resource "aws_cloudwatch_metric_alarm" "alb_response_time_high" {
  alarm_name          = "${var.name_prefix}-alb-response-time-high"
  alarm_description   = "ALB target response time p95 > 400ms"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0.4
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  extended_statistic  = "p95"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  alarm_actions            = local.alarm_actions
  ok_actions               = local.alarm_actions
  treat_missing_data       = "notBreaching"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-alb-response-time-high"
  })
}

###############################################################################
# ElastiCache (Redis) CloudWatch Alarms
###############################################################################

# --- Redis CPU High (>= 85%) ---
resource "aws_cloudwatch_metric_alarm" "redis_cpu_high" {
  alarm_name          = "${var.name_prefix}-redis-cpu-high"
  alarm_description   = "ElastiCache Redis CPU utilization >= 85%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 85
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = 60
  statistic           = "Average"

  dimensions = {
    ReplicationGroupId = var.redis_replication_group_id
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-redis-cpu-high"
  })
}

# --- Redis Memory High (>= 85%) ---
resource "aws_cloudwatch_metric_alarm" "redis_memory_high" {
  alarm_name          = "${var.name_prefix}-redis-memory-high"
  alarm_description   = "ElastiCache Redis memory usage >= 85%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 85
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "DatabaseMemoryUsagePercentage"
  namespace           = "AWS/ElastiCache"
  period              = 60
  statistic           = "Average"

  dimensions = {
    ReplicationGroupId = var.redis_replication_group_id
  }

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-redis-memory-high"
  })
}

###############################################################################
# SQS CloudWatch Alarms
###############################################################################

# --- DLQ Has Messages (> 0) ---
# Any message in the DLQ indicates a processing failure that needs investigation.
resource "aws_cloudwatch_metric_alarm" "sqs_dlq_messages" {
  alarm_name          = "${var.name_prefix}-sqs-dlq-has-messages"
  alarm_description   = "SQS dead letter queue has messages — failed message processing detected"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  evaluation_periods  = 1
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = 60
  statistic           = "Sum"

  dimensions = {
    QueueName = var.sqs_dlq_name
  }

  alarm_actions      = local.alarm_actions
  ok_actions         = local.alarm_actions
  treat_missing_data = "notBreaching"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-sqs-dlq-has-messages"
  })
}

# --- Main Queue Age of Oldest Message (> 300 seconds) ---
# Messages older than 5 minutes suggest consumers are failing or overwhelmed.
resource "aws_cloudwatch_metric_alarm" "sqs_queue_age" {
  alarm_name          = "${var.name_prefix}-sqs-queue-message-age-high"
  alarm_description   = "SQS oldest message age > 300 seconds — potential consumer backlog"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 300
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  metric_name         = "ApproximateAgeOfOldestMessage"
  namespace           = "AWS/SQS"
  period              = 60
  statistic           = "Maximum"

  dimensions = {
    QueueName = var.sqs_queue_name
  }

  alarm_actions      = local.alarm_actions
  ok_actions         = local.alarm_actions
  treat_missing_data = "notBreaching"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-sqs-queue-message-age-high"
  })
}

###############################################################################
# CloudWatch Dashboard
# Provides a single-pane-of-glass view of all critical infrastructure metrics.
###############################################################################

resource "aws_cloudwatch_dashboard" "overview" {
  dashboard_name = "${var.name_prefix}-overview"

  dashboard_body = jsonencode({
    widgets = [
      # =====================================================================
      # Row 1: ECS Metrics
      # =====================================================================
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "ECS CPU & Memory Utilization"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          period  = 300
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { label = "CPU %" }],
            ["AWS/ECS", "MemoryUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { label = "Memory %" }]
          ]
          yAxis = {
            left = {
              min   = 0
              max   = 100
              label = "Percent"
            }
          }
          annotations = {
            horizontal = [
              {
                label = "Alarm threshold"
                value = 85
                color = "#d62728"
              }
            ]
          }
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "ECS Running Tasks"
          view    = "singleValue"
          region  = var.aws_region
          period  = 60
          metrics = [
            ["ECS/ContainerInsights", "RunningTaskCount", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { label = "Running Tasks" }]
          ]
        }
      },

      # =====================================================================
      # Row 2: RDS Metrics
      # =====================================================================
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "RDS CPU & Connections"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          period  = 300
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.db_instance_id, { label = "CPU %", yAxis = "left" }],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.db_instance_id, { label = "Connections", yAxis = "right" }]
          ]
          yAxis = {
            left = {
              min   = 0
              max   = 100
              label = "CPU %"
            }
            right = {
              min   = 0
              label = "Connections"
            }
          }
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "RDS Free Storage Space"
          view    = "singleValue"
          region  = var.aws_region
          period  = 300
          metrics = [
            ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", var.db_instance_id, { label = "Free Storage (bytes)" }]
          ]
        }
      },

      # =====================================================================
      # Row 3: ALB Metrics
      # =====================================================================
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6
        properties = {
          title   = "ALB Request Count & 5xx Errors"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          period  = 300
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix, { label = "Requests", stat = "Sum" }],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix, { label = "5xx Errors", stat = "Sum", color = "#d62728" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6
        properties = {
          title   = "ALB Response Time (p95)"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          period  = 60
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, { label = "p95 Response Time", stat = "p95" }]
          ]
          yAxis = {
            left = {
              min   = 0
              label = "Seconds"
            }
          }
          annotations = {
            horizontal = [
              {
                label = "SLA threshold (400ms)"
                value = 0.4
                color = "#d62728"
              }
            ]
          }
        }
      },

      # =====================================================================
      # Row 4: Redis & SQS Metrics
      # =====================================================================
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6
        properties = {
          title   = "Redis CPU & Memory"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          period  = 300
          metrics = [
            ["AWS/ElastiCache", "CPUUtilization", "ReplicationGroupId", var.redis_replication_group_id, { label = "CPU %" }],
            ["AWS/ElastiCache", "DatabaseMemoryUsagePercentage", "ReplicationGroupId", var.redis_replication_group_id, { label = "Memory %" }]
          ]
          yAxis = {
            left = {
              min   = 0
              max   = 100
              label = "Percent"
            }
          }
          annotations = {
            horizontal = [
              {
                label = "Alarm threshold"
                value = 85
                color = "#d62728"
              }
            ]
          }
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 18
        width  = 12
        height = 6
        properties = {
          title   = "SQS Messages"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          period  = 300
          metrics = [
            ["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", var.sqs_queue_name, { label = "Main Queue Messages" }],
            ["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", var.sqs_dlq_name, { label = "DLQ Messages", color = "#d62728" }],
            ["AWS/SQS", "ApproximateAgeOfOldestMessage", "QueueName", var.sqs_queue_name, { label = "Oldest Message Age (s)", yAxis = "right" }]
          ]
          yAxis = {
            left = {
              min   = 0
              label = "Message Count"
            }
            right = {
              min   = 0
              label = "Age (seconds)"
            }
          }
        }
      }
    ]
  })
}
