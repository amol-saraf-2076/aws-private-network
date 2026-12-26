output "vpc_id" {
  description = "ID of the isolated VPC."
  value       = aws_vpc.lab.id
}

output "private_subnets" {
  description = "Subnet IDs keyed by app-a and app-b."
  value       = { for k, subnet in aws_subnet.isolated : k => subnet.id }
}

output "route_table_id" {
  description = "Shared application route table ID."
  value       = aws_route_table.private.id
}

output "s3_endpoint_id" {
  description = "Gateway endpoint ID for downstream policy references."
  value       = aws_vpc_endpoint.s3.id
}
