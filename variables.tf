variable "bucket_name" {
  description = "Existing regional S3 bucket for object reads in the commercial AWS partition."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Supply a bucket name, without an ARN, path or wildcard."
  }
}

variable "object_prefix" {
  description = "Folder path ending in / or an empty string for every key in the bucket."
  type        = string
  default     = ""
  nullable    = false

  validation {
    condition     = var.object_prefix == "" || can(regex("^[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*/$", var.object_prefix))
    error_message = "Use a relative folder such as builds/prod/ with no wildcards."
  }
}

variable "vpc_cidr" {
  description = "Optional aligned IPv4 /16 through /24. Overrides the bundled network layout."
  type        = string
  default     = null

  validation {
    condition     = var.vpc_cidr == null ? true : try(cidrhost(var.vpc_cidr, 0) == split("/", var.vpc_cidr)[0] && can(cidrnetmask(var.vpc_cidr)) && can(regex("/(1[6-9]|2[0-4])$", var.vpc_cidr)), false)
    error_message = "Choose an IPv4 network boundary between /16 and /24."
  }
}

variable "tags" {
  description = "Tags for the VPC, subnets, route table and endpoint. Subnet names use the application keys."
  type        = map(string)
  default     = {}
  nullable    = false
}
