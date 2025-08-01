# Testing Your Web Certificate

## Technical Background

After creating a wildcard web certificate in [22 Creating A Web Certificate](../../exercise-22/docs/documentation-22.md), this exercise focuses on installing and testing it on a web server (Nginx) with HTTPS enabled.  
The goal is to ensure:
- The certificate is correctly installed on the web server.
- All relevant DNS names (apex and subdomains) resolve to the server.
- HTTPS connections work without certificate errors (except for the expected **staging certificate warning** during testing).

!!! info
    The Nginx default configuration already includes a **self-signed snakeoil certificate**.  
    In production, you must replace it with a trusted certificate, such as one generated from Let's Encrypt.

## Solution 

### Prerequisits

Create the same files and folder structure as done before in exercise [22 Creating A Web Certificate](../../exercise-22/docs/documentation-22.md).

### Creating a Record

1. Add DNS secret and new server alias to `config.auto.tfvars`:

```terraform
dns_zone       = "g03.sdi.hdm-stuttgart.cloud."
server_names   = ["www", "mail", "cloud"]
server_ip      = "1.2.3.4"
server_count   = 1
server_base_name = "work"
dns_secret = "g11.key:"
```

2. Generate the certificate:

```bash
terraform init
terraform apply
```

### Configuring Nginx on the Server

1. login into the server:

```bash
ssh root@<your-server-address>
```

2. Modify `/etc/nginx/sites-available/default` to enable SSL:

```bash
# SSL configuration
listen 443 ssl default_server;
listen [::]:443 ssl default_server;

ssl_certificate     /path/to/certificate.pem;
ssl_certificate_key /path/to/private.pem;

include snippets/snakeoil.conf;
```

3. Test the configuration:

```bash
nginx -t
systemctl restart nginx
```

4. Verify HTTPS access by opening these addresses in your browser:

```url
https://g11.sdi.hdm-stuttgart.cloud
https://www.g11.sdi.hdm-stuttgart.cloud
https://mail.g11.sdi.hdm-stuttgart.cloud
```

!!! Note
    Inspect the certificate to ensure it includes g03.sdi.hdm-stuttgart.cloud and *.g03.sdi.hdm-stuttgart.cloud.

5. Switch to production:

Update the ACME provider URL to `https://acme-v02.api.letsencrypt.org/directory` and regenerate the certificate. Copy the new certificate to the server and verify HTTPS access again.

## Related Links

[DNS](https://en.wikipedia.org/wiki/Domain_Name_System)

[Understanding Web Certificates](https://www.youtube.com/watch?v=T4Df5_cojAs)

[DNS Provider](https://registry.terraform.io/providers/vancluever/acme/latest/docs)

[rfc2135](https://datatracker.ietf.org/doc/html/rfc2136)

[Terraform Provider Configuration](https://registry.terraform.io/providers/vancluever/acme/latest/docs/guides/dns-providers-rfc2136)

[ACME Cert](https://registry.terraform.io/providers/vancluever/acme/latest/docs/resources/certificate)

[Terraform local_file](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)

[acme 2.23.2](https://github.com/vancluever/terraform-provider-acme/releases/tag/v2.23.2)

