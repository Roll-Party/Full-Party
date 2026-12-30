output "instance_name" {
  description = "Lightsail instance name (open it with browser-based SSH in the Lightsail console)."
  value       = aws_lightsail_instance.api.name
}

output "instance_public_ip" {
  description = "Public IPv4 of the instance. It changes if the instance is stopped and started; the Cloudflare Tunnel does not depend on it."
  value       = aws_lightsail_instance.api.public_ip_address
}

output "backup_bucket" {
  description = "Lightsail bucket for encrypted database dumps."
  value       = aws_lightsail_bucket.backups.name
}
