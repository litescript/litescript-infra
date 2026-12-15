# Infrastructure Architecture

## Management Model

OpenTofu provisions infrastructure resources. Ansible manages operating system and application configuration within those resources.

Environment-specific configuration is maintained separately from reusable infrastructure definitions.

## Provisioning

- Proxmox VE virtualization platform
- Unprivileged Linux containers
- Scoped API credentials
- Configurable storage and networking
- SSH public key authentication

## Sentinel

Sentinel is a dedicated infrastructure monitoring container.

- Debian Linux
- 1 CPU core
- 1024 MiB RAM
- 512 MiB swap
- 8 GiB storage
- DHCP networking
- Uptime Kuma managed through an Ansible role

## Design Principles

- Declarative infrastructure provisioning
- Idempotent configuration management
- Least-privilege access
- Secure defaults
- Separation of code, configuration, credentials, and state
- Reproducible deployments

## Roadmap

- [x] OpenTofu provisioning
- [x] Ansible inventory and connectivity
- [x] Configuration management role scaffolding
- [x] Initial idempotency verification
- [ ] Uptime Kuma deployment
- [ ] Internal service monitoring
- [ ] Application data backup and restoration
- [ ] External monitoring
- [ ] Status API integration
