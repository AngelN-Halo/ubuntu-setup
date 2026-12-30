# Ubuntu setup

Run from a regular sudo account on a fresh Ubuntu system with systemd and curl.

```bash
curl -fsSL https://raw.githubusercontent.com/AngelN-Halo/ubuntu-setup/main/ubuntu-setup.sh -o ubuntu-setup.sh && sudo bash ubuntu-setup.sh
```

Append `--passwordless-sudo` to grant the invoking user unrestricted sudo without password prompts. Omit it to keep the current sudo policy.

The script sets America/Chicago, updates APT packages without allowing removals, and installs Ubuntu's Docker packages with Compose and Buildx when available on fresh installations. It enables Docker at boot and grants the invoking account root-equivalent Docker group access. Reconnect after setup for group membership to take effect. Reboot manually if prompted.
