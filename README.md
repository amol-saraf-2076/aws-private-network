# AWS Private Network for S3 Artifact Reads

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS Provider](https://img.shields.io/badge/AWS%20Provider-5.x-FF9900?logo=amazonaws)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A small, reusable Terraform module that provisions an AWS VPC with two private application subnets in separate Availability Zones and an S3 gateway VPC endpoint. The endpoint policy allows `s3:GetObject` only for the configured bucket and optional object prefix.

The module is intentionally focused: it creates no Internet Gateway, NAT Gateway, EC2 instance, S3 bucket, IAM role, or security group.

## Architecture

```mermaid
flowchart TD
  A[Private app subnet A] --> R[Shared route table]
  B[Private app subnet B] --> R
  R --> E[S3 gateway VPC endpoint]
  E --> S[Existing regional S3 bucket]
```

Both subnets use the same route table. The S3 gateway endpoint adds the service route; this module does not add a default route to the internet.

## Features

- One VPC and two private subnets across two available Availability Zones.
- No automatic public IPv4 assignment on the subnets.
- One shared route table and an S3 gateway VPC endpoint.
- Endpoint policy scoped to `s3:GetObject` for one existing bucket and optional prefix.
- Optional custom IPv4 VPC CIDR and common resource tags.
- Terraform plan tests with a mocked AWS provider, plus Python tests for the bundled CIDR layout.

## Requirements

| Component | Requirement |
| --- | --- |
| Terraform | 1.6 or later for module use; 1.7 or later to run the mocked Terraform tests |
| AWS provider | 5.x |
| AWS region | Commercial AWS region with at least two available Availability Zones |
| S3 bucket | Existing bucket in the same region as the VPC endpoint |

The caller must configure AWS credentials and an AWS provider. The module does not create or manage the S3 bucket.

## Usage

The module is published in the [Terraform Registry](https://registry.terraform.io/modules/amol-saraf-2076/private-network/aws). Pin a version in your root configuration:

```hcl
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
  region = "ap-south-1"
}

module "private_network" {
  source  = "amol-saraf-2076/private-network/aws"
  version = "1.0.0"

  bucket_name   = "example-lab-artifacts"
  object_prefix = "builds/prod/"

  tags = {
    Project     = "artifact-reader"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

output "vpc_id" {
  value = module.private_network.vpc_id
}

output "private_subnets" {
  value = module.private_network.private_subnets
}
```

Then run:

```sh
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review the plan and confirm the CIDR ranges do not overlap with connected networks before applying.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `bucket_name` | `string` | Required | Name of an existing S3 bucket in the VPC's region. Supply the bucket name, not an ARN or URL. |
| `object_prefix` | `string` | `""` | Optional relative key prefix ending in `/`, such as `builds/prod/`. Empty string permits object reads across the bucket through this endpoint. |
| `vpc_cidr` | `string` | `null` | Optional aligned IPv4 network from /16 through /24. If omitted, the bundled `10.42.0.0/16` layout is used. For a custom CIDR, two subnets are derived using four additional prefix bits. |
| `tags` | `map(string)` | `{}` | Tags applied to the VPC, subnets, route table, and endpoint. Subnet `Name` tags are set to `app-a` and `app-b`. |

## Outputs

| Name | Description |
| --- | --- |
| `vpc_id` | ID of the VPC. |
| `private_subnets` | Map of `app-a` and `app-b` to subnet IDs. |
| `route_table_id` | ID of the shared route table. |
| `s3_endpoint_id` | ID of the S3 gateway VPC endpoint. |

## Security and access boundaries

The endpoint policy limits requests that traverse this endpoint to `s3:GetObject` on the configured bucket/prefix. It is an additional authorization layer, not a grant of access by itself.

Workloads still need suitable identity-based IAM permissions. The S3 bucket policy must also allow the request, and objects encrypted with a customer-managed KMS key require the appropriate KMS permissions. This endpoint policy does not prevent access to the bucket through other network paths or endpoints.

The module creates no compute resources or IAM identities. Review the endpoint policy, caller IAM policy, bucket policy, and KMS key policy together before production use.

## Testing

Run the tests from the repository root:

```sh
python -m unittest -v
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
```

The Python tests check the bundled network ranges for containment, overlap, and expected subnet indexes. The Terraform tests use a mocked AWS provider to check subnet placement, public-IP settings, endpoint policy scope, custom CIDR allocation, and invalid prefix rejection. No AWS account or deployed infrastructure is required for these tests; provider installation requires registry connectivity.

GitHub Actions runs the Python and Terraform checks on pushes and pull requests.

## Contributing

Bug reports and pull requests are welcome. Please include a focused description, test any behavior changes, and never commit credentials, Terraform state, account identifiers, or other sensitive environment data. See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

Released under the [MIT License](LICENSE).
