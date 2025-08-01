# Create Volume
resource "hcloud_volume" "volume" {
  count    = var.server_count
  name     = "volume-${count.index + 1}"
  size      = 10
  location = "hel1"
  format    = "xfs"
  automount = false
}

resource "hcloud_volume_attachment" "volume_attachment" {
  count     = var.server_count
  server_id = hcloud_server.web[count.index].id
  volume_id = hcloud_volume.volume[count.index].id
}
