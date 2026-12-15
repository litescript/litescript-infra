# Litescript Infrastructure

Infrastructure as code for the Litescript homelab.

This project separates infrastructure provisioning from system
configuration, with an emphasis on reproducibility, idempotency,
security, and portability.

## Toolchain

- **OpenTofu:** Infrastructure provisioning.
- **Ansible:** Operating system and application configuration.
- **Proxmox VE:** Virtualization and container platform.
- **pass:** Local credential management.
- **Git:** Version control and infrastructure change history.

## Repository Structure

- `tofu/` — Infrastructure resource definitions, variables, and outputs.
- `ansible/` — Playbooks, inventory examples, and configuration roles.
- `docs/` — Architecture and project documentation.

## Prerequisites

- OpenTofu
- Ansible
- Access to a Proxmox VE instance
- Appropriately scoped Proxmox API credentials
- SSH key pair for managed hosts
- Debian LXC template available on the target Proxmox node
- `pass` or an equivalent credential manager

## Environment Configuration

For a new checkout, create local configuration files from the
provided examples:

```bash
cp tofu/terraform.tfvars.example tofu/terraform.tfvars
cp ansible/inventory.example.ini ansible/inventory.ini
cp ansible/group_vars/monitoring.example.yml ansible/group_vars/monitoring.yml
```

Customize these files for the target environment before proceeding.

Environment-specific configuration is excluded from version control.
Do not overwrite existing local configuration when updating the
repository.

## Provisioning

Export the Proxmox API token using your preferred credential manager.

For example, using `pass`:

```bash
export PROXMOX_VE_API_TOKEN="$(pass show proxmox/opentofu | head -n 1)"
```

From the repository root:

```bash
cd tofu
tofu init
tofu validate
tofu plan
tofu apply
```

Always review proposed infrastructure changes before applying them.

### Infrastructure State

OpenTofu currently uses a local state backend.

State files must be securely backed up and must not be committed
to version control.

Use a single designated provisioning host until shared state
management is implemented. Do not independently provision the same
environment from multiple checkouts.

## Configuration

From the repository root:

```bash
cd ansible
ansible-inventory -i inventory.ini --graph
ansible monitoring -i inventory.ini -m ping
ansible-playbook -i inventory.ini site.yml --limit monitoring
```

Configuration tasks should be idempotent wherever possible.
Repeated execution against a correctly configured host should
produce no unnecessary changes.

## Managed Infrastructure

### Sentinel

A dedicated infrastructure monitoring container provisioned by
OpenTofu and configured by Ansible.

Uptime Kuma deployment is currently under development.

See [Architecture](docs/architecture.md) for additional details.

## Security

- Never commit credentials, private keys, state files, or saved
  execution plans.
- Use scoped API tokens and least-privilege permissions.
- Enable TLS certificate verification by default.
- Separate environment-specific configuration from reusable code.
- Commit provider dependency lock files.
- Maintain secure backups of local configuration and state.
- Keep sensitive operational documentation outside public
  version control.

## Project Status

This project is under active development.

- [x] OpenTofu provisioning
- [x] Environment-specific variable separation
- [x] Ansible inventory and connectivity
- [x] Initial configuration role
- [x] Idempotency verification
- [ ] Uptime Kuma deployment
- [ ] Internal service monitoring
- [ ] Application data backup and restoration
- [ ] External monitoring
- [ ] Shared infrastructure state management
- [ ] Service status integration
