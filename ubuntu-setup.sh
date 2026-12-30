#!/usr/bin/env bash
set -euo pipefail

# Run as your regular Ubuntu account, or via sudo. Pass --passwordless-sudo
# to grant that account unrestricted sudo without a password.
passwordless=no
case "${1:-}" in
  --passwordless-sudo) passwordless=yes ;;
  '') ;;
  *) echo "Usage: bash ubuntu-setup.sh [--passwordless-sudo]" >&2; exit 2 ;;
esac

if (( EUID != 0 )); then
  exec sudo -- bash "$0" "$@"
fi
account=${SUDO_USER:-}
if [[ ! $account =~ ^[a-z_][a-z0-9_-]*$ || $account == root ]] || ! id "$account" >/dev/null; then
  echo "Run this from your regular Ubuntu account using sudo." >&2
  exit 1
fi
source /etc/os-release
[[ $ID == ubuntu ]] || { echo "This script requires Ubuntu." >&2; exit 1; }

timedatectl set-timezone America/Chicago
export DEBIAN_FRONTEND=noninteractive
apt_options=(-o DPkg::Lock::Timeout=300 -o Acquire::Retries=3 -o Dpkg::Options::=--force-confold)
apt-get "${apt_options[@]}" -o APT::Update::Error-Mode=any update
apt-get "${apt_options[@]}" -y --no-remove full-upgrade

# Keep existing Docker installations. Use Ubuntu packages on a fresh install.
if ! command -v docker >/dev/null; then
  packages=(docker.io)
  for package in docker-compose-v2 docker-buildx; do
    if apt-cache show "$package" >/dev/null 2>&1; then
      packages+=("$package")
    fi
  done
  apt-get "${apt_options[@]}" -y --no-remove install "${packages[@]}"
fi
systemctl enable --now docker.service
usermod -aG docker "$account"

if [[ $passwordless == yes ]]; then
  visudo -c
  umask 077
  rule=$(mktemp /etc/sudoers.d/.ubuntu-setup.XXXXXX)
  trap 'rm -f -- "$rule"' EXIT
  printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$account" > "$rule"
  chmod 0440 "$rule"
  visudo -cf "$rule"
  mv -f -- "$rule" "/etc/sudoers.d/99-ubuntu-setup-$account"
  trap - EXIT
  visudo -c
fi

timedatectl show -p Timezone --value
docker --version
systemctl is-active docker
echo "Reconnect as $account to use Docker without sudo."
if [[ -f /run/reboot-required ]]; then
  echo "Ubuntu requests a reboot. Run sudo reboot when ready."
fi
