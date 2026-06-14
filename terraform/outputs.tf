output "instance_ips" {
  description = "Public IPs of created instances"
  value       = [for instance in google_compute_instance.vm : instance.network_interface[0].access_config[0].nat_ip]
}

output "instance_names" {
  description = "Names of created instances"
  value       = [for instance in google_compute_instance.vm : instance.name]
}
