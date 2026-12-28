# Security Policy

## Supported versions

Security fixes are intended for the latest published version of this module. Users should review release notes and update to a supported version.

## Reporting a vulnerability

Please do not report exploitable vulnerabilities in a public issue. Use GitHub's private vulnerability reporting feature for this repository, if available. Include the affected version, impact, reproduction details, and a suggested mitigation where possible.

Do not include AWS credentials, access keys, Terraform state, account identifiers, or other sensitive information in a report.

## Scope notes

This module creates a VPC, private subnets, a route table, and an S3 gateway endpoint. Its endpoint policy is an additional restriction on requests traversing that endpoint; it does not grant IAM permissions or prevent access through other network paths. Review identity policies, bucket policies, and KMS key policies as part of the deployment's security design.
