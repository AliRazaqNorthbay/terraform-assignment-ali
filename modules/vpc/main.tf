resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "ecom-vpc"
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "ecom-igw"
  })
}

# Public subnets
resource "aws_subnet" "public" {
  for_each = {
    for idx, cidr in var.public_subnet_cidrs :
    idx => {
      cidr = cidr
      az   = var.azs[idx]
    }
  }

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "ecom-public-${each.value.az}"
    Tier = "public"
  })
}

# App (private) subnets
resource "aws_subnet" "app" {
  for_each = {
    for idx, cidr in var.app_subnet_cidrs :
    idx => {
      cidr = cidr
      az   = var.azs[idx]
    }
  }

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(var.tags, {
    Name = "ecom-app-${each.value.az}"
    Tier = "app"
  })
}

# Data (private) subnets
resource "aws_subnet" "data" {
  for_each = {
    for idx, cidr in var.data_subnet_cidrs :
    idx => {
      cidr = cidr
      az   = var.azs[idx]
    }
  }

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(var.tags, {
    Name = "ecom-data-${each.value.az}"
    Tier = "data"
  })
}

locals {
  az_to_public_subnet_id = {
    for _, subnet in aws_subnet.public :
    subnet.availability_zone => subnet.id
  }
}

# Elastic IPs for NAT Gateways (per AZ)
resource "aws_eip" "nat" {
  for_each = var.enable_nat_per_az ? toset(var.azs) : []

  domain = "vpc"

  tags = merge(var.tags, {
    Name = "ecom-nat-eip-${each.key}"
  })
}

# NAT Gateways (one per AZ)
resource "aws_nat_gateway" "this" {
  for_each = var.enable_nat_per_az ? {
    for az in var.azs : az => az
  } : {}

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = local.az_to_public_subnet_id[each.key]

  tags = merge(var.tags, {
    Name = "ecom-nat-${each.key}"
  })

  depends_on = [aws_internet_gateway.this]
}

# Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "ecom-public-rt"
  })
}

resource "aws_route" "public_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# Private route tables per AZ (for app and data subnets)
resource "aws_route_table" "private" {
  for_each = var.enable_nat_per_az ? {
    for az in var.azs : az => az
  } : {}

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "ecom-private-rt-${each.key}"
  })
}

resource "aws_route" "private_nat" {
  for_each               = aws_route_table.private
  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.key].id
}

# Associate app subnets with private route tables
resource "aws_route_table_association" "app" {
  for_each = {
    for k, subnet in aws_subnet.app :
    k => subnet
  }

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.value.availability_zone].id
}

# Associate data subnets with private route tables
resource "aws_route_table_association" "data" {
  for_each = {
    for k, subnet in aws_subnet.data :
    k => subnet
  }

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.value.availability_zone].id
}

# CloudWatch Log Group for VPC Flow Logs
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/ecom-flow-logs"
  retention_in_days = 30

  tags = merge(var.tags, {
    Name = "ecom-vpc-flow-logs"
  })
}

data "aws_iam_policy_document" "vpc_flow_logs_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "vpc_flow_logs" {
  name               = "ecom-vpc-flow-logs-role"
  assume_role_policy = data.aws_iam_policy_document.vpc_flow_logs_assume.json

  tags = var.tags
}

data "aws_iam_policy_document" "vpc_flow_logs" {
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams"
    ]

    resources = [
      aws_cloudwatch_log_group.vpc_flow_logs.arn,
      "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
    ]
  }
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name   = "ecom-vpc-flow-logs-policy"
  role   = aws_iam_role.vpc_flow_logs.id
  policy = data.aws_iam_policy_document.vpc_flow_logs.json
}

resource "aws_flow_log" "this" {
  vpc_id          = aws_vpc.this.id
  log_destination = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn    = aws_iam_role.vpc_flow_logs.arn
  traffic_type    = "ALL"

  tags = merge(var.tags, {
    Name = "ecom-vpc-flow-logs"
  })
}

