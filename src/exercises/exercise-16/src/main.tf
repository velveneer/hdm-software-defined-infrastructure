
# Create Server SSH Key Pair
resource "tls_private_key" "host" {
  algorithm = "ED25519"
}

# Add local SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  name       = var.loginUser_name
  public_key = file("~/.ssh/id_ed25519.pub")
}

# Add SSH key and Volume to userData.yml
resource "local_file" "user_data" {
  content = templatefile("tpl/userData.yml", {
    host_ed25519_private = indent(4, tls_private_key.host.private_key_openssh)
    host_ed25519_public  = tls_private_key.host.public_key_openssh
    devopsSSHPublicKey   = hcloud_ssh_key.loginUser.public_key
    volume_name          = hcloud_volume.volume01.name
    volume_id            = hcloud_volume.volume01.id
  })
  filename = "gen/userData.yml"
}

# Genereate known_hosts file
resource "local_file" "known_hosts" {
  content         = "${hcloud_server.web.ipv4_address} ${tls_private_key.host.public_key_openssh}"
  filename        = "gen/known_hosts"
  file_permission = "644"
}

# Genereate SSH Wrapper
resource "local_file" "ssh_script" {
  content = templatefile("tpl/ssh.sh", {
    ip = "${hcloud_server.web.ipv4_address}"
    devopsName = "${var.loginUser_name}"
  })
  filename        = "gen/ssh.sh"
  file_permission = "700"
  depends_on      = [local_file.known_hosts]
}

# Generate SCP Wrapper
resource "local_file" "scp_script" {
  content         = templatefile("${path.module}/tpl/scp.sh", {})
  filename        = "${path.module}/bin/scp"
  file_permission = "755"
  depends_on      = [local_file.known_hosts]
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