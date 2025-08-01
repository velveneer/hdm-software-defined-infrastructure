variable "api_token_hetzner" {
  type = string
  sensitive = true
}

variable "loginUser_name" {
  type = string
  sensitive = true
}

variable "dns_secret" {
  type = string
  sensitive = true
}

# DNS Input Variables
variable "dns_zone" {
  type        = string
  description = "DNS zone must end with a dot"
  validation {
    condition     = can(regex("\\.$", var.dns_zone))
    error_message = "dns_zone must end with a dot (e.g., g11.sdi.hdm-stuttgart.cloud.)"
  }
}

variable "server_ip" {
  type        = string
  description = "IPv4 address of the server"
}

variable "server_name" {
  type        = string
  description = "Canonical server name"
}

variable "server_aliases" {
  type        = list(string)
  description = "A list of aliases (CNAMEs) pointing to the server"
  validation {    
    error_message = "Aliases must be unique and must not match the canonical server name."
    condition     = length(distinct(var.server_aliases)) == length(var.server_aliases) && !contains(var.server_aliases, var.server_name)
  }
}

variable "server_count" {
  type = number
  validation {
    condition     = var.server_count > 0 && var.server_count <= 10
    error_message = "Server count must be between 1 and 10."
  }
}

variable "server_base_name" {
  type = string
  description = "Base name for the servers (will be appended with -1, -2, etc.)"
}
