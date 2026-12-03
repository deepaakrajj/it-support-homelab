#!/usr/bin/env bash
# Default-deny inbound; allow SSH + HTTP only. MySQL stays bound to 127.0.0.1.
set -euo pipefail
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'SSH'
ufw allow 80/tcp comment 'HTTP'
ufw --force enable
ufw status verbose
