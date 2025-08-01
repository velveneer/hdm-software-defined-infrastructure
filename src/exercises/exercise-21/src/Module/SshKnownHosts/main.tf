resource "local_file" "known_hosts" {
  count    = var.server_count
  content  = "${var.servers[count.index]}.${var.dnsZone} ${var.host_public_keys[count.index]}"
  filename = "gen/known_hosts_${count.index}"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  count = var.server_count
  content = templatefile("${path.module}/tpl/ssh.sh", {
    dns = "${var.servers[count.index]}.${var.dnsZone}"
    loginName = "${var.loginName}"
  })
  filename = "${var.servers[count.index]}/bin/ssh"
  file_permission = "700"
  depends_on      = [local_file.known_hosts]
}

resource "local_file" "scp_wrapper" {
  content = templatefile("${path.module}/tpl/scp.sh", {
    loginName = "${var.loginName}"
  })
  filename = "bin/scp"
  file_permission = "0755"
}