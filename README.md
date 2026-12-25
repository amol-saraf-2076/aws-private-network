# Private AWS network with an S3 gateway endpoint

Two application subnets use separate availability zones in Mumbai by default. Both use a dedicated route table. The design omits NAT and internet gateways. A gateway endpoint gives the subnets a route to regional S3.

```mermaid
flowchart TD
  A[App subnet A] --> R[Private route table]
  B[App subnet B] --> R
  R --> E[S3 gateway endpoint]
  E --> S[Regional S3 artifact bucket]
```

## Validate

    python -m unittest -v
    terraform init -backend=false
    terraform validate

The Python tests check CIDR containment, overlap and zone indexes against networks.json. Terraform 1.6+ needs provider registry access for initialization. CI includes a separate Terraform validation job.

## Review a plan

Replace the example bucket ARN in main.tf with your own regional bucket path. With sandbox AWS credentials, run `terraform plan`. Expect a VPC, two subnets, one route table, two associations and one endpoint. No bucket or instance is created. Review network overlap with any peered networks before deployment.

The endpoint restricts requests to object reads on the specified path. Callers still need appropriate access. If an object fetch fails, check the subnet association, S3 prefix list route, bucket region, endpoint policy, identity permissions and any encryption key permissions. A list operation falls outside this endpoint policy.

If you deploy in a disposable account, remove dependent workloads first and review `terraform plan -destroy` before running `terraform destroy`. Keep state private.
