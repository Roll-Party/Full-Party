variable "allowed_account_ids" {
  description = "The only AWS account(s) this configuration may touch. No default on purpose: Terraform refuses to run against any other account (for example the Maré one)."
  type        = list(string)

  validation {
    condition     = length(var.allowed_account_ids) == 1 && alltrue([for id in var.allowed_account_ids : can(regex("^[0-9]{12}$", id))])
    error_message = "Provide exactly one 12-digit AWS account ID."
  }
}

variable "region" {
  description = "AWS region. us-east-1 is what the Full Party account allows for Lightsail (observed on 2026-12-30); other regions are denied by an organization policy."
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "Availability zone of the Lightsail instance."
  type        = string
  default     = "us-east-1a"
}

variable "name" {
  description = "Prefix for every resource name."
  type        = string
  default     = "full-party"
}

variable "bundle_id" {
  description = "Lightsail instance plan. small_3_0 = 2 GB RAM, 2 vCPU, 60 GB SSD, US$ 12/month. medium_3_0 = 4 GB, US$ 24/month."
  type        = string
  default     = "small_3_0"
}

variable "blueprint_id" {
  description = "Operating system image."
  type        = string
  default     = "ubuntu_24_04"
}

variable "backup_bucket_bundle_id" {
  description = "Lightsail bucket plan for encrypted database dumps. small_1_0 = 5 GB, US$ 1/month."
  type        = string
  default     = "small_1_0"
}

variable "snapshot_time_utc" {
  description = "Daily automatic snapshot time, UTC (HH:00). 06:00 UTC is 03:00 in Brasília."
  type        = string
  default     = "06:00"
}

variable "ssh_allowed_cidrs" {
  description = "Extra IPv4 CIDRs allowed to reach SSH (for example your own IP as x.x.x.x/32). Empty means only the Lightsail browser-based SSH."
  type        = list(string)
  default     = []
}
