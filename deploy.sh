#!/usr/bin/env bash
# Manual deploy, for when GitHub Actions isn't an option. Pushing to main does the same thing.
# Sends site/ to the server's home-deploy.sh (server/home-deploy.sh here), which swaps it into
# /var/www/home. Uses your own `hetzner` SSH login.
set -euo pipefail
cd "$(dirname "$0")"
COPYFILE_DISABLE=1 tar -C site -czf - . \
  | ssh -o ServerAliveInterval=5 -o ConnectTimeout=10 hetzner /root/home-deploy.sh
