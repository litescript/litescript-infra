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

## Distributed monitoring

The monitoring infrastructure consists of two observers:

- Sentinel: internal infrastructure monitoring.
- Watchtower: external observation and heartbeat monitoring.

Both observers use the same Ansible-managed Uptime Kuma
role, with distribution-specific runtime installation
and configurable network binding.

Sentinel reports its availability to Watchtower through
a restricted HTTPS push endpoint using a systemd timer.

### Security boundaries

- External monitoring administration is accessible
  through SSH port forwarding.
- Public heartbeat ingress permits only the push endpoint.
- Heartbeat credentials are retrieved from an encrypted
  password store during Ansible execution.
- Each observer has independently revocable notification
  credentials.

### Known limitations

- Watchtower and the notification server share a failure
  domain.
- Heartbeats verify HTTP responsiveness, not internal
  monitoring scheduler health.
- Monitor definitions and notification accounts are
  currently configured manually.
- Reverse proxy configuration remains manually managed.
- Persistent application backups and restore procedures
  are pending.
- Red Hat prerequisites are validated rather than
  automatically installed.

## Roadmap

- [x] OpenTofu provisioning
- [x] Ansible inventory and connectivity
- [x] Configuration management role scaffolding
- [x] Initial idempotency verification
- [x] Uptime Kuma deployment
- [x] Internal service monitoring (Sentinel)
- [x] Authenticated notification infrastructure (ntfy)
- [x] Cross-distribution configuration management
- [x] External monitoring (Watchtower)
- [x] Authenticated observer heartbeats
- [x] Failure detection and recovery verification
- [ ] Application data backup and restoration
- [ ] Infrastructure state backup and restoration
- [ ] Declarative monitor configuration
- [ ] Status API integration
- [ ] Maintenance state management
- [ ] Family portal status indicators
