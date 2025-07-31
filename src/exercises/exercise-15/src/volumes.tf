resource "hcloud_volume" "volume01" {
  name      = "volume1"
  size      = 10
  location = "hel1"
  server_id = hcloud_server.web.id
  automount = true
  format    = "xfs"
}