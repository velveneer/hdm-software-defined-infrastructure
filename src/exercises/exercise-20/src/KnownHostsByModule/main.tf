
# Create Server SSH Key Pair
resource "tls_private_key" "host" {
  algorithm = "ED25519"
}

# Split up Key Pair
resource "local_file" "server_private_key" {
  content         = tls_private_key.host.private_key_pem
  filename        = "gen/host_private_key.pem"
  file_permission = "600"
}

resource "local_file" "server_public_key" {
  content         = tls_private_key.host.public_key_openssh
  filename        = "gen/host_public_key.pub"
  file_permission = "644"
}

# Add local SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  name       = var.loginUser_name
  public_key = file("~/.ssh/id_ed25519.pub")
}

# Add SSH key and Volume to userData.yml
resource "local_file" "user_data" {
  content = templatefile("tpl/userData.yml", {
    host_ed25519_private = local_file.server_private_key.content
    host_ed25519_public  = local_file.server_public_key.content
    devopsSSHPublicKey   = hcloud_ssh_key.loginUser.public_key
    volume_name          = hcloud_volume.volume01.name
    volume_id            = hcloud_volume.volume01.id
  })
  filename = "gen/userData.yml"
}

# Create a server
resource "hcloud_server" "web" {
  name         = "web"
  image        = "debian-12"
  server_type  = "cx22"
  firewall_ids = [hcloud_firewall.sshFw.id]
  ssh_keys     = [hcloud_ssh_key.loginUser.id]
  user_data    = local_file.user_data.content
}

# Link module to server
module "createSshKnownHosts" {
  source              = "../Module/SshKnownHosts"
  loginName           = hcloud_ssh_key.loginUser.name
  ip4Address          = hcloud_server.web.ipv4_address
  public_key          = local_file.server_public_key.content
  dnsZone             = var.dns_zone
  serverName          = var.server_name
}
