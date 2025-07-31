# Display ip and datacenter on start
output "web_ip_addr" {
  value       = hcloud_server.web.ipv4_address
  description = "The server's IPv4 address"
}

output "web_datacenter" {
  value       = hcloud_server.web.datacenter
  description = "The server's datacenter"
}