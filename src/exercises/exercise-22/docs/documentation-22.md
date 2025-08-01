# Creating A Web Certificate

## Technical Background

Web certificates (SSL/TLS) provide secure encrypted connections (HTTPS) and authenticate the identity of websites. They ensure that traffic between client and server is encrypted and that clients can trust they are connecting to the correct service.

This exercise focuses on using **Terraform** with the **ACME provider** to automatically request and generate a **wildcard certificate** for an entire DNS zone. A wildcard certificate secures both the zone apex (e.g., `example.domain.com`) and all its subdomains (e.g., `*.example.domain.com`).

!!! info
    Wildcard certificates are issued **only** via DNS-01 challenges, which verify domain ownership by adding a special TXT record to the DNS zone.  

Terraform uses:
- The **ACME provider** to interact with Let's Encrypt.
- The **rfc2136 DNS provider** to automate DNS record creation for the challenge.
- The **local_file resource** to save the generated key and certificate.

!!! warning
    Always use the **staging URL** `https://acme-staging-v02.api.letsencrypt.org/directory` while testing.  
    Production URLs are **rate-limited** and can block you for hours if too many requests fail.

## Solution

### Prerequisits

Create the same files and folder structure as done before in exercise [21 Creating A Fixed Number Of Servers](../../exercise-21/docs/documentation-21.md).

### Register ACME Provider and Account Key

1. Add the provider ACME to the `/KnownHostsByModule/providers.tf`:

```terraform
provider "acme" {
  server_url = "https://acme-staging-v02.api.letsencrypt.org/directory"
}
```

2. Define the required ACME version inside `required_providers`:

```terraform
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
    dns = {
      source  = "hashicorp/dns"
      version = "~> 3.0"
    }

    acme = {
      source = "vancluever/acme"
    }
  }
  required_version = ">= 0.13"
}
```

!!! Note 
  The ACME provider version must be at least v2.23.2 due to DNS-related issues.
  
  Do not set a fixed version so Terraform always uses the latest one.

3. Exchange the TLS resource to the RSA alhorithm inside the `/KnownHostsByModule/main.tf`:

```terraform
resource "tls_private_key" "private_key" {
  algorithm = "RSA"
}
```

!!! info
  This key uniquely identifies your ACME account and is used to sign all certificate requests.

4. Register the ACME account with the ACME registration resource inside the `/KnownHostsByModule/main.tf`:

```terraform
resource "acme_registration" "reg" {
  account_key_pem = tls_private_key.private_key.private_key_pem
  email_address   = "jr125@hdm-stuttgart.de"
}
```

!!! warning
  Use a valid email address. Let's Encrypt uses it for expiry and security notifications.

### Configure the Certificate

1. Request a wildcard certificate with the ACME certificate resource:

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

!!! info
   - dnsZone: Base zone (e.g., g03.sdi.hdm-stuttgart.cloud)
   - dns_secret: TSIG secret key for RFC2136 authentication
   - subject_alternative_names: Adds *.zone to secure all subdomains.

!!! warning
  If the DNS record does not propagate in time, Let's Encrypt validation will fail.
  Re-run terraform apply after fixing DNS issues.


1. Save the certificate and the private key locally:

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



!!! success
  After running terraform apply, you will find:
  - gen/certificate.pem: The wildcard certificate
  - gen/private.pem: The corresponding private key
  - DNS TXT records are automatically created for validation

  After a successful run, you have a fully automated TLS certificate generation workflow that can be reused and triggered whenever certificates need renewal.

  These can now be installed on your web server.


## Related Links

[DNS](https://en.wikipedia.org/wiki/Domain_Name_System)

[Understanding Web Certificates](https://www.youtube.com/watch?v=T4Df5_cojAs)

[DNS Provider](https://registry.terraform.io/providers/vancluever/acme/latest/docs)

[rfc2135](https://datatracker.ietf.org/doc/html/rfc2136)

[Terraform Provider Configuration](https://registry.terraform.io/providers/vancluever/acme/latest/docs/guides/dns-providers-rfc2136)

[ACME Cert](https://registry.terraform.io/providers/vancluever/acme/latest/docs/resources/certificate)

[Terraform local_file](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)

[acme 2.23.2](https://github.com/vancluever/terraform-provider-acme/releases/tag/v2.23.2)

