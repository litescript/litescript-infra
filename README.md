# Litescript Infrastructure

Infrastructure as code and operational automation for the Litescript homelab.

This project separates infrastructure provisioning, system configuration, monitoring, and data protection, with an emphasis on reproducibility, idempotency, security, portability, and recoverability.

## Engineering Philosophy

Change must be embraced, defined, and observed.

Infrastructure should be managed through explicitly declared desired states, deliberate transitions, and observable outcomes.

A declared intention is not evidence of a successful outcome.

## Toolchain

| Technology | Responsibility |
|---|---|
| OpenTofu | Infrastructure provisioning |
| Ansible | System and application configuration |
| Proxmox VE | Virtualization and container platform |
| Uptime Kuma | Infrastructure and service monitoring |
| ntfy | Authenticated push notifications |
| Restic | Encrypted, deduplicated backups and recovery |
| systemd | Service execution, scheduling, and credential delivery |
| Caddy | Reverse proxy and TLS termination |
| Backblaze B2 | Off-site backup storage |
| pass | Local credential management |
| Git | Version control and infrastructure change history |

## Repository Structure

```text
litescript-infra/
├── tofu/       # Infrastructure provisioning
├── ansible/    # Configuration management
├── backup/     # Backup policy definitions
└── docs/       # Architecture and operational documentation
```

Environment-specific configuration, credentials, infrastructure state, and sensitive operational documentation are excluded from public version control.

## Architecture

The infrastructure is organized into four complementary layers:

- **Provisioning:** Define and create infrastructure resources.
- **Configuration:** Establish and maintain desired system and application states.
- **Observability:** Monitor service availability and deliver actionable notifications.
- **Recoverability:** Protect critical data and verify restoration capabilities.

Each layer has distinct responsibilities and should remain independently maintainable wherever practical.

## Prerequisites

Requirements vary according to the infrastructure components being deployed.

### Provisioning

- OpenTofu
- Access to a Proxmox VE instance
- Appropriately scoped Proxmox API credentials
- SSH key pair for provisioned hosts
- Compatible LXC template available on the target node

### Configuration

- Ansible
- Required Ansible collections
- SSH or local access to managed hosts
- Appropriate privilege escalation permissions
- Compatible Python environment on managed hosts

### Backup Infrastructure

- Restic
- systemd with encrypted credential support
- Accessible backup repositories
- Appropriate storage credentials
- Host and TPM support where TPM-bound credential encryption is used

## Environment Configuration

For a new checkout, create local configuration files from the
provided examples as applicable.

### Base Configuration

```bash
cp tofu/terraform.tfvars.example tofu/terraform.tfvars
cp ansible/inventory.example.ini ansible/inventory.ini
```

### Monitoring and VPS Configuration

```bash
cp ansible/group_vars/monitoring.example.yml ansible/group_vars/monitoring.yml
cp ansible/group_vars/vps.example.yml ansible/group_vars/vps.yml
```

### Local Ansible Experiment

```bash
cp ansible/group_vars/local.example.yml ansible/group_vars/local.yml
cp ansible/host_vars/localhost.example.yml ansible/host_vars/localhost.yml
```

### Workstation Backup Configuration

```bash
cp ansible/host_vars/workstation.example.yml ansible/host_vars/workstation.yml

cp backup/policies/workstation/include.example.txt backup/policies/workstation/include.txt
cp backup/policies/workstation/exclude.example.txt backup/policies/workstation/exclude.txt
```

Customize the host configuration, repository destinations, execution
user, credential references, and backup policies for the target
environment.

The host configuration filename must correspond to the inventory
hostname.

Backup repositories and encrypted systemd credentials must be
initialized separately before executing backup jobs.

Backup timers are disabled by default in the example configuration.
Enable them only after verifying successful backup execution and
restoration.

### Ansible Dependencies

Install required Ansible collections:

```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

### Configuration Privacy

Host variables, group variables, and machine-specific backup policies
are excluded from version control by default. Only explicitly named
example files are intended for public distribution.

Customize all applicable configuration files before deployment.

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

State files must be securely backed up and must not be committed to version control.

Use a single designated provisioning host until shared state management is implemented. Do not independently provision the same environment from multiple checkouts.

## Configuration Management

From the repository root:

```bash
cd ansible
ansible-inventory -i inventory.ini --graph
```

Verify connectivity before applying configuration:

```bash
ansible monitoring -i inventory.ini -m ping
```

Apply configuration to the intended infrastructure group:

```bash
ansible-playbook -i inventory.ini site.yml --limit monitoring
```

For locally managed workstations requiring privilege escalation:

```bash
ansible-playbook -i inventory.ini site.yml \
    --limit workstations --ask-become-pass
```

Configuration tasks should be idempotent wherever possible. Repeated execution against a correctly configured host should produce no unnecessary changes.

## Managed Infrastructure

### Sentinel

An internal infrastructure monitoring container provisioned by OpenTofu and configured by Ansible.

Sentinel runs Uptime Kuma and monitors internal infrastructure, application availability, DNS resolution, gateway reachability, and external connectivity.

### Watchtower

An external Uptime Kuma instance operating outside the home infrastructure's failure domain.

Watchtower monitors publicly accessible services and receives authenticated heartbeats from Sentinel, allowing home infrastructure availability to be observed externally.

The Uptime Kuma role supports Debian and Red Hat family systems, with platform-specific dependency and runtime management.

### Notification Infrastructure

A self-hosted ntfy service provides authenticated infrastructure notifications.

Notification publishers and subscribers use separate identities and scoped access permissions.

Caddy provides HTTPS access to the notification service and a restricted external heartbeat endpoint.

## Backup and Recovery

The backup architecture uses Restic to maintain encrypted, deduplicated repositories across independent storage destinations.

### Design

- Independent local and off-site backup repositories.
- Declarative, host-specific inclusion and exclusion policies.
- Reusable Ansible role for backup configuration.
- Independent systemd services and timers for each backup job.
- Encrypted systemd credentials for unattended authentication.
- Host-and-TPM-bound credential encryption where supported.
- Storage mount validation to prevent unintended local writes.
- Explicit service exit status and journal-based execution records.
- Independently maintained recovery credentials.

Backup services execute with the permissions of their configured service user rather than requiring unrestricted root access.

### Execution Model

Ansible deploys backup policies, execution scripts, systemd services, and timers.

Systemd manages scheduling, runtime credential delivery, execution, and logging.

Restic manages repository encryption, deduplication, snapshots, integrity verification, and restoration.

Local and off-site jobs are independent so that failure of one storage destination does not inherently prevent protection through another.

### Verification

Backup creation alone does not establish recoverability.

Repository integrity checks and actual restoration exercises are required to demonstrate that protected data can be recovered.

The initial workstation deployment has successfully demonstrated:

- Local and off-site encrypted backups.
- Incremental deduplication.
- Full repository integrity verification.
- Restoration of critical documents and infrastructure state.
- Independent credential recovery.
- Unattended local repository authentication.
- Successful execution of an Ansible-managed backup service.

Local backup scheduling is configured. Off-site scheduling remains pending provider access resolution.

Retention management, backup monitoring, deletion resistance, and application-consistent backups remain under development.

## Security

- Never commit credentials, private keys, state files, or saved execution plans.
- Use scoped API tokens and least-privilege permissions.
- Enable TLS certificate verification by default.
- Separate environment-specific configuration from reusable code.
- Commit provider dependency lock files.
- Use dedicated service identities where practical.
- Avoid persistent plaintext credentials.
- Validate storage prerequisites before executing backups.
- Maintain secure backups of local configuration and infrastructure state.
- Maintain independent access to recovery credentials.
- Keep sensitive operational documentation outside public version control.

## Operational Principles

- Inspect existing state before making changes.
- Validate configuration before deployment.
- Review proposed infrastructure changes before applying them.
- Prefer incremental, reversible changes.
- Preserve functioning systems until their replacements are verified.
- Treat failures as observable outcomes requiring investigation.
- Verify recovery rather than assuming recoverability.
- Document known limitations and unresolved operational issues.

## Documentation

- [Infrastructure Architecture](docs/architecture.md)
- [Notification Infrastructure](docs/notifications.md)

Sensitive environment details and operational incident records are maintained separately from public documentation.

## Project Status

This project is under active development.

### Provisioning and Configuration

- [x] OpenTofu provisioning
- [x] Environment-specific variable separation
- [x] Ansible inventory and connectivity
- [x] Reusable application configuration roles
- [x] Idempotency verification
- [x] Cross-platform application deployment
- [ ] Shared infrastructure state management

### Monitoring and Notifications

- [x] Internal Uptime Kuma deployment
- [x] Internal service monitoring
- [x] External monitoring
- [x] Authenticated infrastructure heartbeats
- [x] Self-hosted notification infrastructure
- [x] Authenticated push notification delivery
- [ ] Declarative monitor configuration
- [ ] Backup execution monitoring
- [ ] Service status integration

### Backup and Recovery

- [x] Encrypted local backup repository
- [x] Encrypted off-site backup repository
- [x] Declarative backup policies
- [x] Local and off-site integrity verification
- [x] Local and off-site restoration tests
- [x] Independent recovery credential storage
- [x] TPM-bound systemd credential delivery
- [x] Reusable Ansible backup role
- [x] Successful local backup service execution
- [x] Local backup timer configuration
- [ ] Scheduled backup execution verification
- [ ] Off-site backup automation
- [ ] Automated retention and pruning
- [ ] Backup deletion resistance
- [ ] Application-consistent data backups
- [ ] Infrastructure-wide backup coverage
- [ ] Full disaster recovery exercises

## Direction

The long-term objective is infrastructure that can be provisioned, configured, observed, maintained, and recovered through deliberate, reproducible processes.

The goal is not merely to automate individual tasks, but to engineer reliable transitions between existing and desired states.
