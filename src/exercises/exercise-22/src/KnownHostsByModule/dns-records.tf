# A record for root domain (e.g., gxy.sdi.hdm-stuttgart.cloud -> 1.2.3.4)
resource "dns_a_record_set" "canonical" {
    zone        = var.dns_zone
    name        = var.server_name
    addresses   = [var.server_ip]
    ttl         = 10
}

# A record for root domain (e.g., gxy.sdi.hdm-stuttgart.cloud -> 1.2.3.4)
resource "dns_a_record_set" "root" {
    zone        = var.dns_zone
    name        = var.server_name 
    addresses   = [var.server_ip]
    ttl         = 10
}
# CNAME aliases for each entry in server_aliases (e.g., www -> workhorse)
resource "dns_a_record_set" "aliases" {
  count     = length(var.server_aliases)
  zone      = var.dns_zone
  name      = var.server_aliases[count.index]
  addresses = [var.server_ip]
  ttl       = 10
}

resource "dns_a_record_set" "records" {
  count     = var.server_count
  zone      = var.dns_zone
  name      = local.servers[count.index]
  addresses = [hcloud_server.web[count.index].ipv4_address]
  ttl       = 10
}
