mock_provider "aws" {
  mock_data "aws_region" {
    defaults = { name = "ap-south-1" }
  }
  mock_data "aws_availability_zones" {
    defaults = { names = ["ap-south-1a", "ap-south-1b"] }
  }
}

variables {
  bucket_name   = "example-lab-artifacts"
  object_prefix = "builds/"
}

run "isolated" {
  command = plan

  assert {
    condition     = length(aws_subnet.isolated) == 2 && alltrue([for s in aws_subnet.isolated : !s.map_public_ip_on_launch]) && length(distinct([for s in aws_subnet.isolated : s.availability_zone])) == 2
    error_message = "Require two distinct zones without automatic public IPs."
  }
  assert {
    condition     = jsondecode(aws_vpc_endpoint.s3.policy).Statement[0].Resource[0] == "arn:aws:s3:::example-lab-artifacts/builds/*" && join(",", jsondecode(aws_vpc_endpoint.s3.policy).Statement[0].Action) == "s3:GetObject"
    error_message = "Endpoint access should be scoped to object reads under builds/."
  }
}

run "custom_range" {
  command = plan
  variables {
    vpc_cidr = "10.20.0.0/24"
  }
  assert {
    condition     = aws_subnet.isolated["app-b"].cidr_block == "10.20.0.16/28"
    error_message = "The second subnet must use the next /28."
  }
}

run "reject_wildcard" {
  command = plan
  variables {
    object_prefix = "*/"
  }
  expect_failures = [var.object_prefix]
}
