# Define Hetzner cloud provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
  required_version = ">= 0.13"
}

# Ass SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  name       = var.loginUser_name
  public_key = file("~/.ssh/id_ed25519.pub")
}

# Add SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  name = var.loginUser_name
  public_key = file("~/.ssh/id_ed25519.pub")
}

# Create a server
resource "hcloud_server" "helloServer" {
  name         = "hello"
  image        =  "debian-12"
  server_type  =  "cx22"   
  firewall_ids = [hcloud_firewall.sshFw.id]
  ssh_keys = [hcloud_ssh_key.loginUser.id]
}
