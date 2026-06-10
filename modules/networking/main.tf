# =============================================================================
# Networking Module - Main Resources
# =============================================================================
# Creates VPC, subnets (public, private-app, private-data), Internet Gateway,
# NAT Gateways (HA-optional), route tables, and VPC Flow Logs.
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc"
  }
}

# -----------------------------------------------------------------------------
# Public Subnets
# -----------------------------------------------------------------------------
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-public-${var.availability_zones[count.index]}"
    Tier = "public"
  }
}

# -----------------------------------------------------------------------------
# Private Application Subnets
# -----------------------------------------------------------------------------
resource "aws_subnet" "private_app" {
  count = length(var.private_app_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_app_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.project_name}-${var.environment}-private-app-${var.availability_zones[count.index]}"
    Tier = "private-app"
  }
}

# -----------------------------------------------------------------------------
# Private Data Subnets
# -----------------------------------------------------------------------------
resource "aws_subnet" "private_data" {
  count = length(var.private_data_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_data_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.project_name}-${var.environment}-private-data-${var.availability_zones[count.index]}"
    Tier = "private-data"
  }
}

# -----------------------------------------------------------------------------
# Internet Gateway
# -----------------------------------------------------------------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${var.environment}-igw"
  }
}

# -----------------------------------------------------------------------------
# Elastic IPs for NAT Gateways
# When enable_ha_nat = true, create one EIP per AZ; otherwise create just one.
# -----------------------------------------------------------------------------
resource "aws_eip" "nat" {
  count  = var.enable_ha_nat ? length(var.availability_zones) : 1
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-${var.environment}-nat-eip-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.main]
}

# -----------------------------------------------------------------------------
# NAT Gateways
# When enable_ha_nat = true, one NAT GW per public subnet (HA);
# otherwise a single NAT GW in the first public subnet.
# -----------------------------------------------------------------------------
resource "aws_nat_gateway" "main" {
  count = var.enable_ha_nat ? length(var.availability_zones) : 1

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = {
    Name = "${var.project_name}-${var.environment}-nat-gw-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.main]
}

# -----------------------------------------------------------------------------
# Public Route Table
# -----------------------------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${var.environment}-public-rt"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# -----------------------------------------------------------------------------
# Private Route Tables
# When enable_ha_nat = true: one route table per AZ, each pointing to its own NAT GW
# When enable_ha_nat = false: one route table shared by all private subnets,
#                             pointing to the single NAT GW
# -----------------------------------------------------------------------------
resource "aws_route_table" "private" {
  count  = var.enable_ha_nat ? length(var.availability_zones) : 1
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.enable_ha_nat ? "${var.project_name}-${var.environment}-private-rt-${count.index + 1}" : "${var.project_name}-${var.environment}-private-rt"
  }
}

resource "aws_route" "private_nat" {
  count = var.enable_ha_nat ? length(var.availability_zones) : 1

  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[count.index].id
}

# --- Private App Subnet Route Table Associations ---
resource "aws_route_table_association" "private_app" {
  count = length(var.private_app_subnet_cidrs)

  subnet_id      = aws_subnet.private_app[count.index].id
  route_table_id = var.enable_ha_nat ? aws_route_table.private[count.index].id : aws_route_table.private[0].id
}

# --- Private Data Subnet Route Table Associations ---
resource "aws_route_table_association" "private_data" {
  count = length(var.private_data_subnet_cidrs)

  subnet_id      = aws_subnet.private_data[count.index].id
  route_table_id = var.enable_ha_nat ? aws_route_table.private[count.index].id : aws_route_table.private[0].id
}

# -----------------------------------------------------------------------------
# VPC Flow Logs
# -----------------------------------------------------------------------------
resource "aws_flow_log" "main" {
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = var.flow_log_group_arn
  iam_role_arn         = var.flow_log_role_arn

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc-flow-logs"
  }
}
