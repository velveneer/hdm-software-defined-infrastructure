
variable "loginName" {
  type        = string
  description = "User Name"
}

variable "dnsZone" {
  type        = string
  description = "DNS Zone of the server"
}

variable "serverName" {
  type        = string
  description = "name of the server"
}

variable "server_base_name" {
  type        = string
  description = "name of the server"
}

variable "server_count" {
  type        = string
  description = "Number of servers"
}

variable "servers" {
  type        = list(string)
  description = "User Name"
}

variable "host_public_keys" {
  type        = list(string)
  description = "User Name"
}