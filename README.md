# AWS private network for S3 artifact reads

Run workloads in two availability zones without adding a NAT gateway or an internet gateway. Both subnets share one route table. An S3 gateway endpoint permits `GetObject` for a bucket and optional folder you choose.

```mermaid
flowchart TD
  A[App subnet A] --> R[Private route table]
  B[App subnet B] --> R
  R --> E[S3 gateway endpoint]
  E --> S[Regional artifact bucket]
```

## Use the module

Requires Terraform 1.6+, AWS provider 5.x and two available zones in a commercial AWS region. Clone the repository into a directory called `network` beside your root configuration. Replace the example bucket with an existing bucket in the same region.

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "artifacts" {
  source        = "../network"
  bucket_name   = "example-lab-artifacts"
  object_prefix = "builds/prod/"
  tags          = { Project = "artifact-reader" }
}

output "subnets" {
  value = module.artifacts.private_subnets
}
```

Run `terraform init` and `terraform plan` in the calling directory. Expect seven resources including two subnet associations. No bucket, instance or IAM role is created. Check for overlap with connected networks before applying.

## Inputs

| Name | Type | Default | Purpose |
| --- | --- | --- | --- |
| bucket_name | string | required | Regional S3 bucket name |
| object_prefix | string | empty | Relative folder ending in /, empty allows reads across the bucket |
| vpc_cidr | string | null | Default 10.42.0.0/16 with 10.42.10.0/24 and 10.42.20.0/24. An explicit /16–/24 uses the first two subnets with four additional prefix bits |
| tags | map(string) | {} | Resource tags. Subnet Name tags use app-a and app-b |

## Outputs

| Name | Value |
| --- | --- |
| vpc_id | VPC ID |
| private_subnets | Map from app-a and app-b to subnet IDs |
| route_table_id | Shared private route table ID |
| s3_endpoint_id | S3 gateway endpoint ID |

## Access and troubleshooting

The endpoint policy restricts traffic through this endpoint. It does not grant caller permissions or restrict other routes into the bucket. Bucket listing and writes are excluded. Test with a known object key. For an access error, check the route table association, S3 prefix list, region, identity and bucket policies, and KMS permissions for encrypted objects.

## Test and contribute

From this checkout, run the following with Python 3 and Terraform 1.7+ for provider mocking. Provider installation requires registry connectivity.

```sh
python -m unittest -v
terraform init -backend=false
terraform validate
terraform test
```

The Python tests check the bundled CIDRs. Mock plans check zone separation, public IP settings, endpoint permissions and custom subnet allocation. Include a regression test with behavior changes. Remove account identifiers and state from bug reports.

## Migration from the standalone lab

Move provider configuration and default tags to the caller. Replace the region variable with the caller's provider region and supply the bucket name. Leave vpc_cidr unset to preserve the sample ranges. Moving existing resources into a child module changes their state addresses. Back up state, map each resource to its new module address with moved blocks and review the plan for replacements before applying.

[MIT license](LICENSE) · [GitLab project](https://gitlab.com/amol-saraf-2076/aws-private-network)
