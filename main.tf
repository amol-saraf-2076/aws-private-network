data "aws_region" "current" {}

data "aws_availability_zones" "regional" {
  state = "available"
  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

locals {
  defaults = jsondecode(file("${path.module}/networks.json"))
  vpc_cidr = coalesce(var.vpc_cidr, local.defaults.vpc)
  subnets = {
    for key, subnet in local.defaults.subnets : key => {
      index = subnet.index
      cidr  = var.vpc_cidr == null ? subnet.cidr : cidrsubnet(local.vpc_cidr, 4, subnet.index)
    }
  }
}

resource "aws_vpc" "lab" {
  cidr_block           = local.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = var.tags
}

resource "aws_subnet" "isolated" {
  for_each                = local.subnets
  vpc_id                  = aws_vpc.lab.id
  availability_zone       = data.aws_availability_zones.regional.names[each.value.index]
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = false
  tags                    = merge(var.tags, { Name = each.key })
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.lab.id
  tags   = var.tags
}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.isolated
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.lab.id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
  tags              = var.tags
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = ["s3:GetObject"]
      Resource  = ["arn:aws:s3:::${var.bucket_name}/${var.object_prefix}*"]
    }]
  })
}
