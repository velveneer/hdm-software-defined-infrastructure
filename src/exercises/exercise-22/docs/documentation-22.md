

### Prerequisits

The final folder structure will be:
```text
src
├── KnownHostsByModule
│   ├── (bin)
│   │   ├── (scp)
│   │   └── (ssh)
│   ├── (gen)
│   │   └── (known_hosts)
│   ├── (work-1)
│   │   ├── (bin)
│   ├── (work-2)
│   │   ├── (bin)
│   ├── tpl
│   │   └── userData.yml
│   ├── config.auto.tfvars
│   ├── secrets.auto.tfvats
│   ├── main.tf
│   ├── network.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── variables.tf
└── Modules
    └── SshKnownHosts        
        ├── tpl
        │   ├── scp.sh
        │   └── ssh.sh
        ├── main.tf
        └── variables.tf
```
