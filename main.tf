terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "private-network-lab" }
  }
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

data "aws_availability_zones" "regional" {
  state = "available"
  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

locals {
  networks = jsondecode(file("${path.module}/networks.json"))
}

resource "aws_vpc" "lab" {
  cidr_block           = local.networks.vpc
  enable_dns_support   = true
  enable_dns_hostnames = true
}

resource "aws_subnet" "isolated" {
  for_each                = local.networks.subnets
  vpc_id                  = aws_vpc.lab.id
  availability_zone       = data.aws_availability_zones.regional.names[each.value.index]
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = false
  tags                    = { Name = each.key }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.lab.id
}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.isolated
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.lab.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = ["s3:GetObject"]
      Resource  = ["arn:aws:s3:::example-lab-artifacts/*"]
    }]
  })
}

output "private_subnets" {
  value = { for k, subnet in aws_subnet.isolated : k => subnet.id }
}
