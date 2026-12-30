#!/bin/bash
# First-boot setup for the Full Party server (Ubuntu 24.04). No secrets here:
# secrets are placed on the machine by hand, never in Terraform or in Git.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y docker.io docker-compose-v2 gnupg
snap install aws-cli --classic

systemctl enable --now docker

mkdir -p /opt/full-party
chmod 750 /opt/full-party
