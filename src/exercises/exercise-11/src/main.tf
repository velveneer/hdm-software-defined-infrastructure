terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
  required_version = ">= 0.13"
}

provider "hcloud" {
  token = file("../providertoken.key")
}

resource "hcloud_ssh_key" "loginUser" {
  name       = "my-ssh-key"
  public_key = file("~/.ssh/id_ed25519.pub")
}

resource "hcloud_firewall" "sshFw" {
  name = "ssh-firewall"
  rule {
    direction   = "in"
    protocol    = "tcp"
    port        = "22"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "helloServer" {
  name         = "hello"
  image        = "debian-12"
  server_type  = "cx22"
  ssh_keys     = [hcloud_ssh_key.loginUser.id]
  firewall_ids = [hcloud_firewall.sshFw.id]
}