# Define Hetzner cloud provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
    dns = {
      source  = "hashicorp/dns"
      version = "~> 3.0"
    }

    acme = {
      source = "vancluever/acme"
    }
  }
  required_version = ">= 0.13"
}

# Configure the Hetzner Cloud API token
provider "hcloud" {
  token = var.api_token_hetzner
}

# Configure the DNS provider
provider "dns" {
  update {
    server        = "ns1.sdi.hdm-stuttgart.cloud"
    key_name      = "g11.key."  
    key_algorithm = "hmac-sha512"
    key_secret    = var.dns_secret 
  }
}

# Configure the ACME provider
provider "acme" {
  server_url = "https://acme-staging-v02.api.letsencrypt.org/directory"
}
