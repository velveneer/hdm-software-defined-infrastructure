resource "hcloud_volume" "volume01" {
  name      = "volume1"
  size      = 10
  location = "hel1"
  server_id = hcloud_server.web.id
  format    = "xfs"
  automount = false
}

resource "hcloud_volume_attachment" "volume01_attachment" {
  server_id = hcloud_server.web.id
  volume_id = hcloud_volume.volume01.id
}