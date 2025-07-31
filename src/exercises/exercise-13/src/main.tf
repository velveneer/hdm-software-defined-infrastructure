
# Add SSH Public Key
resource "hcloud_ssh_key" "loginUser" {
  name       = var.loginUser_name
  public_key = file("~/.ssh/id_ed25519.pub")
}

# Generate userData.yml
resource "local_file" "user_data" {
  content  = templatefile("tpl/userData.yml", {})
  filename = "gen/userData.yml"
}

# Create a server
resource "hcloud_server" "helloServer" {
  name         = "hello"
  image        =  "debian-12"
  server_type  =  "cx22"   
  firewall_ids = [hcloud_firewall.sshFw.id]
  ssh_keys     = [hcloud_ssh_key.loginUser.id]
  user_data    = local_file.user_data.content
}
