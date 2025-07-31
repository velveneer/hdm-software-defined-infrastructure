terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.44"
    }
  }
}

provider "hcloud" {
  token = file("providertoken.key")
}

resource "hcloud_firewall" "web" {
  name = "allow-ssh-http"
  rule {
    direction   = "in"
    protocol    = "tcp"
    port        = "22"
    source_ips  = ["0.0.0.0/0"]
  }
  rule {
    direction   = "in"
    protocol    = "tcp"
    port        = "80"
    source_ips  = ["0.0.0.0/0"]
  }
}

resource "hcloud_ssh_key" "main" {
  name       = "default-ssh-key"
  public_key = file("~/.ssh/id_rsa.pub")
}

resource "hcloud_server" "nginxServer" {
  name         = "your-server"
  image        = "debian-12"
  server_type  = "cx22"
  ssh_keys     = [hcloud_ssh_key.main.id]
  firewall_ids = [hcloud_firewall.web.id]
  user_data    = file("init.sh")
}
