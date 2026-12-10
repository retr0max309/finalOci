#!/usr/bin/env bash
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y docker.io docker-compose-v2 git curl iptables
systemctl enable --now docker
iptables -C INPUT -p tcp --dport 80 -j ACCEPT || iptables -I INPUT -p tcp --dport 80 -j ACCEPT
mkdir -p /opt/finaloci
curl -fsSL https://raw.githubusercontent.com/retr0max309/finalOci/main/compose.yml -o /opt/finaloci/compose.yml
cd /opt/finaloci
docker compose -f compose.yml pull
docker compose -f compose.yml up -d --no-build
curl -fsSL https://raw.githubusercontent.com/retr0max309/finalOci/main/scripts/release.sh -o /usr/local/sbin/finaloci-release
chmod 0755 /usr/local/sbin/finaloci-release
printf 'ocarun ALL=(root) NOPASSWD: /usr/local/sbin/finaloci-release *\n' > /etc/sudoers.d/finaloci-release
chmod 0440 /etc/sudoers.d/finaloci-release
visudo -cf /etc/sudoers.d/finaloci-release
