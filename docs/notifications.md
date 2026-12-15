# Infrastructure Notifications

## Architecture

Infrastructure monitoring and notification delivery are separate services.

- Uptime Kuma runs on a dedicated Proxmox LXC.
- ntfy runs on an independently hosted VPS.
- Caddy provides HTTPS termination and reverse proxying.
- Mobile clients receive infrastructure outage and recovery notifications.

Both applications are deployed natively using Ansible roles and managed by systemd.

## Authorization

The notification server uses a default-deny authorization policy.

| Identity | Publish | Subscribe |
|----------|---------|-----------|
| Anonymous | Denied | Denied |
| Monitoring service | Allowed | Denied |
| Subscriber | Denied | Allowed |

Permissions are scoped to the infrastructure notification topic.

Credentials are generated and stored outside the repository. Monitoring clients authenticate using access tokens.

## Reverse Proxy

ntfy listens exclusively on a loopback address. Caddy provides public HTTPS access without exposing the application port directly.

The existing Caddy configuration is currently managed outside Ansible.

## Verification

The following behaviors have been verified:

- Idempotent Ansible deployment
- Application health endpoint
- All six authorization scenarios
- External HTTPS connectivity
- Anonymous publishing rejection
- iOS background notification delivery
- Controlled service outage detection
- Service recovery notification

## Recovery Considerations

Application deployment is reproducible through Ansible.

Persistent application data, authentication databases, monitoring definitions, and credentials require separate backup and recovery procedures.

## Known Limitations

- Internal monitoring cannot report failures that prevent it from reaching the notification server.
- iOS background push delivery depends on an external upstream service.
- Application identities and topic permissions are currently configured manually.
- Persistent application data backup and restoration procedures remain to be implemented.

## Next Steps

- Establish and test persistent data backups.
- Implement an independent external observer in Go.
- Normalize monitoring results into a service status interface.
- Integrate service status indicators into the family portal.
- Represent unavailable or stale observations as unknown.
- Automate deployment and verify failure scenarios.
