# Create Volume
resource "hcloud_volume" "volume01" {
  name      = "volume1"
  size      = 10
  server_id = hcloud_server.web.id
  automount = true
  format    = "xfs"
}