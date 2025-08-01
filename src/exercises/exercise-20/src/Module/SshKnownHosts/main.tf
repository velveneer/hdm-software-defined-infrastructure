resource "local_file" "known_hosts" {
  content         = "${var.serverName}.${var.dnsZone} ${var.public_key}"
  filename        = "gen/known_hosts"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  content = templatefile("${path.module}/tpl/ssh.sh", {
    dns = "${var.serverName}.${var.dnsZone}"
    loginName = "${var.loginName}"
  })
  filename = "bin/ssh"
  file_permission = "700"
  depends_on      = [local_file.known_hosts]
}

resource "local_file" "scp_wrapper" {
  content = templatefile("${path.module}/tpl/scp.sh", {
    ip = "${var.ip4Address}"
    loginName = "${var.loginName}"
  })
  filename = "bin/scp"
  file_permission = "0755"
}