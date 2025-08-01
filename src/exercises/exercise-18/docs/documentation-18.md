# Enhancing The Web Server

## Technical Background 

In this exercise, we extend an existing web server by:
1. Registering DNS `A` records pointing to the server.
2. Enabling TLS (HTTPS) using Let's Encrypt certificates.

### Why DNS `A` Records?

A DNS `A` record maps a hostname to an IPv4 address.  
In this exercise you create two records:

- `www.gXY.sdi.hdm-stuttgart.cloud` → Server IP  
- `gXY.sdi.hdm-stuttgart.cloud` → Server IP  

These allow users to reach the server using easy-to-remember domain names instead of raw IP addresses.

TLS (Transport Layer Security) encrypts the connection, ensuring data privacy and integrity. In this exercise **Let's Encrypt** is used to issue free certificates. **staging endpoint** (`--staging`) are initially used to avoid rate limit issues. After successful testing, a requested production certificate will be used.

## Solution 

### Prerequisits

Create the same files and folderstructure as done before in exercise [17 Modules For SSH Host Key Handling](../../exercise-17/docs/documentation-17.md).

The HMAC key for your server is stored inside Moodle.

### Allow HTTPS Traffic in Firewall

1. Add this firewall rule to `/KnownHostsByModule/network.tf`:

```terraform
rule {
  direction  = "in"
  protocol   = "tcp"
  port       = "443"
  source_ips = ["0.0.0.0/0", "::/0"]
}
```

2. Apply changes:

```bash
terraform apply
```

!!! Warning
    Ensure port 443 is open before requesting a certificate.

### Creating a DNS Record

1. Export your HMAC key:

```bash
export HMAC=hmac-sha512:<YOUR_KEY_HMAC_KEY>
```

!!! Note
    This is needed for authentication

2. Add DNS records for both the `www` subdomain and the bare domain with nsupdate:

```bash
nsupdate -y $HMAC
> server ns1.hdm-stuttgart.cloud
> update add www.gXY.sdi.hdm-stuttgart.cloud 10 A <your-server-ip>
> send
> quit

nsupdate -y $HMAC
> server ns1.hdm-stuttgart.cloud
> update add gXY.sdi.hdm-stuttgart.cloud 10 A <your-server-ip>
> send
> quit
```

!!! Warning
    TTL = 10 seconds for testing. In production, a longer TTL is recommended.

3. Verify the records:

```bash
dig +noall +answer @8.8.8.8 www.gXY.sdi.hdm-stuttgart.cloud
dig +noall +answer @8.8.8.8 gXY.sdi.hdm-stuttgart.cloud
```

!!! Note
    Wait for DNS propagation before running Certbot .

### Install Certbot and Request Staging Certificate

1. Update server and install certbot:

```bash
sudo apt update
sudo apt install certbot python3-certbot-nginx
```

2. Request a staging certificate:

```bash
sudo certbot --nginx --staging -d gXY.sdi.hdm-stuttgart.cloud -d www.gXY.sdi.hdm-stuttgart.cloud
```

!!! warning
    Use `--staging` to avoid hitting Let's Encrypt rate limits during testing.

3. Verify HTTPS access:

```bash
curl -I https://gXY.sdi.hdm-stuttgart.cloud
curl -I https://www.gXY.sdi.hdm-stuttgart.cloud
```

!!! Success
    Expected Output: 
    
    ```
    HTTP/2 200
    ```

4. Request production certiface:

```bash
sudo certbot --nginx -d gXY.sdi.hdm-stuttgart.cloud -d www.gXY.sdi.hdm-stuttgart.cloud
```

## Related Links

[DNS](https://en.wikipedia.org/wiki/Domain_Name_System)

[Moodle G11](https://moodle.hdm-stuttgart.de/login/index.php#section-1)

[nsupdates](https://serverless.industries/2020/09/27/dns-nsupdate-howto.en.html)

[Secure Nginx on Debian](https://www.digitalocean.com/community/tutorials/how-to-secure-nginx-with-let-s-encrypt-on-debian-11)

[TLS](https://en.wikipedia.org/wiki/Transport_Layer_Security)

[Rate Limits](https://letsencrypt.org/docs/rate-limits/)

[Staging Environment](https://letsencrypt.org/docs/staging-environment/)

[certbot](https://eff-certbot.readthedocs.io/en/stable/using.html)