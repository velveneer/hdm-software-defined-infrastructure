output "hello_datacenter" {
  value       = hcloud_server.helloServer.datacenter
  description = "Server's datacenter location"
}

output "hello_ip_addr" {
  value       = hcloud_server.helloServer.ipv4_address
  description = "Server's IPv4 address"
}
