# Combining Certificate Generation And Server Creation

## Technical Background

Traditionally, creating a TLS certificate and configuring it on a server are two separate steps:  
1. Request and validate a certificate from a Certificate Authority (CA).  
2. Manually install and configure it on the server.  

This exercise demonstrates how to automate both steps in **a single Terraform configuration** by:  
- Generating a wildcard certificate with the **ACME provider**.  
- Using **cloud-init** via the `user_data` mechanism to configure Nginx with the generated key and certificate.  

!!! info
    This approach creates a fully configured HTTPS-enabled Nginx server immediately at creation time, eliminating the need for manual configuration after deployment.

## Solutions

### Prerequisits

Create the same files and folder structure as done before in exercise [23 Testing Your Web Certificate](../../exercise-23/docs/documentation-23.md).

### Update Cloud-init

Add a `write_files` attribute inside your `/tpl/userData.yml`:

```yml
write_files:
  - path: /etc/nginx/ssl/certificate.pem
    content: |
      ${certificate_pem}
    owner: root:root
    permissions: '0600'

  - path: /etc/nginx/ssl/private.pem
    content: |
      ${private_key_pem}
    owner: root:root
    permissions: '0600'

  - path: /etc/nginx/sites-available/default
    content: |
      server {
        listen 80 default_server;
        listen [::]:80 default_server;

        listen 443 ssl default_server;
        listen [::]:443 ssl default_server;
      
        ssl_certificate /etc/nginx/ssl/certificate.pem;
        ssl_certificate_key /etc/nginx/ssl/private.pem;
        root /var/www/html;

        index index.html index.htm index.nginx-debian.html;

        server_name _;

        location / {
                try_files $uri $uri/ =404;
        }
      }
    owner: root:root
    permissions: '0644'
```

!!! Note
    This overwrite the default Nginx configuration on the server and activates HTTPS on Port 443.

2. Update the run command to restart Nginx:
   
```yml
  # Nginx setup
  - systemctl enable nginx
  - mkdir -p /etc/nginx/ssl
  - rm /var/www/html/*
  - >
  - bash -c 'echo "I\'m Nginx @ $(hostname -I) created $(date -u)" > /var/www/html/index.html'
  - systemctl restart nginx
```

3. Verify HTTPS access by opening these addresses in your browser:

```url
https://g11.sdi.hdm-stuttgart.cloud
https://www.g11.sdi.hdm-stuttgart.cloud
https://mail.g11.sdi.hdm-stuttgart.cloud
```

!!! Note
    Inspect the certificate to ensure it includes g03.sdi.hdm-stuttgart.cloud and *.g011.sdi.hdm-stuttgart.cloud.


## Related Links

[DNS](https://en.wikipedia.org/wiki/Domain_Name_System)

[Understanding Web Certificates](https://www.youtube.com/watch?v=T4Df5_cojAs)

[DNS Provider](https://registry.terraform.io/providers/vancluever/acme/latest/docs)

[rfc2135](https://datatracker.ietf.org/doc/html/rfc2136)

[Terraform Provider Configuration](https://registry.terraform.io/providers/vancluever/acme/latest/docs/guides/dns-providers-rfc2136)

[ACME Cert](https://registry.terraform.io/providers/vancluever/acme/latest/docs/resources/certificate)

[Terraform local_file](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)

[acme 2.23.2](https://github.com/vancluever/terraform-provider-acme/releases/tag/v2.23.2)

