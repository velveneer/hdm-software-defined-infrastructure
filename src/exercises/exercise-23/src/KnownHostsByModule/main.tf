locals {
  servers = [for i in range(var.server_count) : "${var.server_base_name}-${i + 1}"]
}

/* 
# Create Server SSH Key Pair
resource "tls_private_key" "host" {
  count = var.server_count
  algorithm = "ED25519"
}
 */
resource "tls_private_key" "host" {
  count     = var.server_count
  algorithm = "RSA"
}

resource "acme_registration" "reg" {
  count     = var.server_count
  account_key_pem = tls_private_key.host[count.index].private_key_pem
  email_address   = "billituss@googlemail.com"
}

resource "acme_certificate" "certificate" {
  count     = var.server_count
  account_key_pem = acme_registration.reg[count.index].account_key_pem
  common_name     = "*.g11.sdi.hdm-stuttgart.cloud"

  dns_challenge {
    provider = "rfc2136"

    config = {
      RFC2136_NAMESERVER     = "ns1.sdi.hdm-stuttgart.cloud"
      RFC2136_TSIG_ALGORITHM = "hmac-sha512"
      RFC2136_TSIG_KEY       = "g11.key."
      RFC2136_TSIG_SECRET    = var.dns_secret
    }
  }
}

resource "local_file" "private_key" {
  count     = var.server_count
  content  = acme_certificate.certificate[count.index].private_key_pem
  filename = "${path.module}/gen/private.pem"
}

resource "local_file" "certificate" {
  count     = var.server_count
  content  = acme_certificate.certificate[count.index].certificate_pem
  filename = "${path.module}/gen/certificate.pem"
}

# Split up Key Pair
resource "local_file" "server_private_key" {
  count           = var.server_count
  content         = tls_private_key.host[count.index].private_key_pem
  filename        = "gen/host_private_key_${count.index}.pem"
  file_permission = "600"
}

resource "local_file" "server_public_key" {
  count           = var.server_count
  content         = tls_private_key.host[count.index].public_key_openssh
  filename        = "gen/host_public_key_${count.index}.pub"
  file_permission = "644"
}

# Add local SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  count      = var.server_count
  name       = "${var.loginUser_name}-${count.index}"
  public_key = tls_private_key.host[count.index].public_key_openssh
}

# Add SSH key and Volume to userData.yml
resource "local_file" "user_data" {
  count = var.server_count
  content = templatefile("tpl/userData.yml", {
    host_ed25519_private = local_file.server_private_key[count.index].content
    host_ed25519_public  = local_file.server_public_key[count.index].content
    devopsSSHPublicKey   = hcloud_ssh_key.loginUser[count.index].public_key
    volume_name          = hcloud_volume.volume[count.index].name
    volume_id            = hcloud_volume.volume[count.index].id
  })
  filename = "gen/userData_${count.index}.yml"
}

# Create a server
resource "hcloud_server" "web" {
  count        = var.server_count
  name         = local.servers[count.index]
  image        = "debian-12"
  server_type  = "cx22"
  firewall_ids = [hcloud_firewall.sshFw.id]
  ssh_keys     = [hcloud_ssh_key.loginUser[count.index].id]
  user_data    = local_file.user_data[count.index].content
}

# Link module to server
module "createSshKnownHosts" {
  count        = var.server_count
  source              = "../Module/SshKnownHosts"
  loginName           = hcloud_ssh_key.loginUser[count.index].name
  dnsZone             = var.dns_zone
  serverName          = var.server_name 
  server_count         = var.server_count 
  server_base_name      = var.server_base_name 
  host_public_keys   = [for key in tls_private_key.host : key.public_key_openssh]
  servers             = local.servers
}