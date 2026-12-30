provider "aws" {
  region              = var.region
  allowed_account_ids = var.allowed_account_ids

  default_tags {
    tags = {
      project    = "full-party"
      managed_by = "terraform"
    }
  }
}

# One small server runs everything (API, Postgres and the Cloudflare tunnel,
# all in Docker Compose). See README.md for why.
resource "aws_lightsail_instance" "api" {
  name              = "${var.name}-api"
  availability_zone = var.availability_zone
  blueprint_id      = var.blueprint_id
  bundle_id         = var.bundle_id
  user_data         = file("${path.module}/cloud-init.sh")

  add_on {
    type          = "AutoSnapshot"
    snapshot_time = var.snapshot_time_utc
    status        = "Enabled"
  }
}

# Nothing is reachable from the internet except SSH. Traffic reaches the API
# through an outbound-only Cloudflare Tunnel, so ports 80 and 443 stay closed.
resource "aws_lightsail_instance_public_ports" "api" {
  instance_name = aws_lightsail_instance.api.name

  port_info {
    protocol          = "tcp"
    from_port         = 22
    to_port           = 22
    cidr_list_aliases = ["lightsail-connect"]
    cidrs             = var.ssh_allowed_cidrs
  }
}

# Off-machine copy of the encrypted database dumps.
resource "aws_lightsail_bucket" "backups" {
  name         = "${var.name}-backups"
  bundle_id    = var.backup_bucket_bundle_id
  force_delete = false
}

# Lets the instance read and write the bucket without any access key.
resource "aws_lightsail_bucket_resource_access" "api" {
  bucket_name   = aws_lightsail_bucket.backups.name
  resource_name = aws_lightsail_instance.api.name
}
