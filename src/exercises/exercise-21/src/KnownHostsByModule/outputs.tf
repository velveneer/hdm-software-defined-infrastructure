# Display ip and datacenter on start
output "web_ip_addr" {
  value       = [for server in hcloud_server.web : server.ipv4_address]
  description = "The servers' IPv4 addresses"
}

output "web_datacenters" {
  value       = [for server in hcloud_server.web : server.datacenter]
  description = "The servers' datacenters"
}

output "volume_device_names" {
  value       = [for volume in hcloud_volume.volume : volume.linux_device]
  description = "The volumes' device names"
}

output "volume_device_ids" {
  value       = [for volume in hcloud_volume.volume : volume.id]
  description = "The volumes' IDs"
}

output "server_fqdn" {
  description = "Fully qualified domain name of the canonical server"
  value       = "${var.server_name}.${var.dns_zone}"
}

output "alias_fqdns" {
  description = "All alias FQDNs"
  value       = [
    for alias in var.server_aliases : "${alias}.${var.dns_zone}"
  ]
}