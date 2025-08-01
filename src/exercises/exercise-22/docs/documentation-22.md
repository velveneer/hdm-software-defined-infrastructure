# Creating A Web Certificate

## Technical Background

## Solution

### Prerequisits

### Register ACME Provider and Account Key

1. Add the provider ACME to the `/KnownHostsByModule/providers.tf`:

```terraform
provider "acme" {
  server_url = "https://acme-staging-v02.api.letsencrypt.org/directory"
}
```

2. Exchange the TLS resource to the RSA alhorithm inside the `/KnownHostsByModule/main.tf`:

```terraform
resource "tls_private_key" "private_key" {
  algorithm = "RSA"
}
```

3. Register the ACME account with the ACME registration resource inside the `/KnownHostsByModule/main.tf`:

```terraform
resource "acme_registration" "reg" {
  account_key_pem = tls_private_key.private_key.private_key_pem
  email_address   = "jr125@hdm-stuttgart.de"
}
```

### Configure the Certificate

1. Request a wildcard certificate with the ACME certificate resourche:

```terraform
resource "acme_certificate" "certificate" {
  account_key_pem = acme_registration.reg.account_key_pem
  common_name     = "*.g11.sdi.hdm-stuttgart.cloud"

  dns_challenge {
    provider = "rfc2136"

    config = {
      RFC2136_NAMESERVER     = "ns1.sdi.hdm-stuttgart.cloud"
      RFC2136_TSIG_ALGORITHM = "hmac-sha512"
      RFC2136_TSIG_KEY       = "g11.key."
      RFC2136_TSIG_SECRET    = var.dns_secret
    }
  }
}
```

2. Save the certificate and the private key locally:

```terraform
resource "local_file" "private_key" {
  content  = acme_certificate.certificate.private_key_pem
  filename = "${path.module}/gen/private.pem"
}

resource "local_file" "certificate" {
  content  = acme_certificate.certificate.certificate_pem
  filename = "${path.module}/gen/certificate.pem"
}
```

### Deploy and verify

Initialize and apply Terraform inside `/KnownHostsByModule`:

```bash
terraform init
terraform apply
```

## Related Links

[DNS](https://en.wikipedia.org/wiki/Domain_Name_System)

[Understanding Web Certificates](https://www.youtube.com/watch?v=T4Df5_cojAs)

[DNS Provider](https://registry.terraform.io/providers/vancluever/acme/latest/docs)

[rfc2135](https://datatracker.ietf.org/doc/html/rfc2136)

[Terraform Provider Configuration](https://registry.terraform.io/providers/vancluever/acme/latest/docs/guides/dns-providers-rfc2136)

[ACME Cert](https://registry.terraform.io/providers/vancluever/acme/latest/docs/resources/certificate)

[Terraform local_file](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)

[acme 2.23.2](https://github.com/vancluever/terraform-provider-acme/releases/tag/v2.23.2)

