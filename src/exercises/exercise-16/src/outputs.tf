# Display ip and datacenter on start
output "web_ip_addr" {
  value       = hcloud_server.web.ipv4_address
  description = "The server's IPv4 address"
}

output "web_datacenter" {
  value       = hcloud_server.web.datacenter
  description = "The server's datacenter"
}

# Display volume information
output "volume_device_name" {
  value       = hcloud_volume.volume01.linux_device
  description = "The volumes device name"
}

output "volume_device_id" {
  value       = hcloud_volume.volume01.id
  description = "The volumes id"
}
