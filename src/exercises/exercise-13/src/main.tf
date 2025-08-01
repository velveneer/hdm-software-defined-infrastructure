# Create Server SSH Key Pair
resource "tls_private_key" "host" {
  algorithm = "ED25519"
}

# Add local SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  name       = var.loginUser_name
  public_key = file("~/.ssh/id_ed25519.pub")
}

# Add SSH key to userData.yml
resource "local_file" "user_data" {
  content = templatefile("tpl/userData.yml", {
    host_ed25519_private = indent(4, tls_private_key.host.private_key_openssh)
    devopsSSHPublicKey   = hcloud_ssh_key.loginUser.public_key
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