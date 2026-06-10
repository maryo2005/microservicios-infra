###############################################################################
# Cache Module - ElastiCache Redis
# Creates: Subnet Group, Parameter Group, Replication Group,
#          CloudWatch Log Groups for slow-log and engine-log
###############################################################################

# ------------------------------------------------------------------------------
# CloudWatch Log Groups for Redis
# ------------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "redis_slow_log" {
  name              = "/elasticache/${var.name_prefix}/slow-log"
  retention_in_days = var.log_retention_days

  tags = {
    Name        = "/elasticache/${var.name_prefix}/slow-log"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

resource "aws_cloudwatch_log_group" "redis_engine_log" {
  name              = "/elasticache/${var.name_prefix}/engine-log"
  retention_in_days = var.log_retention_days

  tags = {
    Name        = "/elasticache/${var.name_prefix}/engine-log"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# ElastiCache Subnet Group
# ------------------------------------------------------------------------------

resource "aws_elasticache_subnet_group" "main" {
  name       = "${var.name_prefix}-redis-subnet"
  subnet_ids = var.private_data_subnet_ids

  tags = {
    Name        = "${var.name_prefix}-redis-subnet"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# ElastiCache Parameter Group
# ------------------------------------------------------------------------------

resource "aws_elasticache_parameter_group" "main" {
  name   = "${var.name_prefix}-redis7"
  family = "redis7"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  tags = {
    Name        = "${var.name_prefix}-redis7"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# ElastiCache Replication Group
# ------------------------------------------------------------------------------

resource "aws_elasticache_replication_group" "main" {
  replication_group_id = "${var.name_prefix}-redis"
  description          = "Redis cache for microcreditos"

  # Compute
  node_type         = var.cache_node_type
  num_cache_clusters = var.enable_multi_az ? 2 : 1

  # Engine
  engine         = "redis"
  engine_version = "7.1"
  port           = 6379

  # Configuration
  parameter_group_name = aws_elasticache_parameter_group.main.name
  subnet_group_name    = aws_elasticache_subnet_group.main.name
  security_group_ids   = [var.elasticache_security_group_id]

  # High Availability
  multi_az_enabled           = var.enable_multi_az
  automatic_failover_enabled = var.enable_multi_az

  # Encryption
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  auth_token                 = var.redis_auth_token

  # Maintenance & Snapshots
  auto_minor_version_upgrade = true
  snapshot_retention_limit   = var.environment == "prod" ? 7 : 1
  snapshot_window            = "05:00-06:00"
  maintenance_window         = "Mon:06:00-Mon:07:00"

  # Notifications
  notification_topic_arn = var.sns_topic_arn != "" ? var.sns_topic_arn : null

  # Log Delivery - Slow Log
  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis_slow_log.name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "slow-log"
  }

  # Log Delivery - Engine Log
  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis_engine_log.name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "engine-log"
  }

  tags = {
    Name        = "${var.name_prefix}-redis"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}
