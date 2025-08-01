# Creating Host With Corresponding DNS entries

## Technical Background 

## Solution

### Prerequisits

Create the same files and folder structure as done before in exercise [19 Creating Host With Corresponding DNS entries](../../exercise-20/docs/documentation-20.md).

### Configuring Known Host Generator

1. Add DNS Zone and Server Name Variable to `/Module/SshKnownHosts/variables.tf`:

```terraform
variable "dnsZone" {
  type        = string
  description = "DNS Zone of the server"
}

variable "serverName" {
  type        = string
  description = "name of the server"
}
```

2. Update the Known Host Wrapper ressource in `/Module/SshKnownHosts/main.tf`:

```terraform
resource "local_file" "known_hosts" {
  content         = "${var.serverName}.${var.dnsZone} ${var.public_key}"
  filename        = "gen/known_hosts"
  file_permission = "644"
}
```

3. Add variables in `/KnownHostsByModule/main.tf` to üass the DNS Zone and Server Name to Module from parent:

```terraform
module "createSshKnownHosts" {
  source              = "../Module/SshKnownHosts"
  loginName           = hcloud_ssh_key.loginUser.name
  ip4Address          = hcloud_server.web.ipv4_address
  public_key          = local_file.server_public_key.content
  dnsZone             = var.dns_zone
  serverName          = var.server_name
}
```

### Use DNS Name instead of IP in `ssh.sh`

1. Create Variable that replaces old `ip` variable and combines and stores DNS Name and DNS Zone inside `local_file` ressource for `ssh.sh`:

```terraform
resource "local_file" "ssh_script" {
  content = templatefile("${path.module}/tpl/ssh.sh", {
    dns = "${var.serverName}.${var.dnsZone}"
    loginName = "${var.loginName}"
  })
  filename = "bin/ssh"
  file_permission = "700"
  depends_on      = [local_file.known_hosts]
}
```

2. Replace `ip` with `dns` inside the `ssh.sh` template:

```terraform
#!/usr/bin/env bash

GEN_DIR=$(dirname "$0")/../gen

ssh \
  -o UserKnownHostsFile="$GEN_DIR/known_hosts" \
  -o IdentitiesOnly=yes \
  -i ~/.ssh/id_ed25519 \
  ${loginName}@${dns}
```

### Deploy and Verify

1. Initialize and apply Terraform inside `/KnownHostsByModule`:

```bash
terraform init
terraform apply
```

!!! Success
    There should be new `/KnownHostsByModule/bin/ssh` and  `/KnownHostsByModule/gen/known_host`

    They should look like this:

    gen/known_hosts:

    ```
    workhorse.gxy.sdi.hdm-stuttgart.cloud ssh-ed25519 AAAAC3N...at8e8JL3rr
    ```

    bin/ssh:

    ```
    #!/usr/bin/env bash

    GEN_DIR=$(dirname "$0")/../gen

    ssh -o UserKnownHostsFile="$GEN_DIR/known_hosts" devops@workhorse.gxy.sdi.hdm-stuttgart.cloud "$@"

    #end
    ```

## Related Links

[DNS](https://en.wikipedia.org/wiki/Domain_Name_System)

[Terraform Variables](https://developer.hashicorp.com/terraform/language/values/variables)

[DNS Record Types](https://en.wikipedia.org/wiki/List_of_DNS_record_types#A)

[Terraform Count](https://developer.hashicorp.com/terraform/language/meta-arguments/count)

[Terraform Validation Rules](https://developer.hashicorp.com/terraform/language/values/variables#custom-validation-rules)

[Terraform Distinct Function](https://developer.hashicorp.com/terraform/language/functions/distinct)

[Terraform Contains](https://developer.hashicorp.com/terraform/language/functions/contains)

