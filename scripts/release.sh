#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID -eq 0 ]] || exit 1
commit="${1:-}"
[[ $commit =~ ^[0-9a-f]{40}$ ]] || { echo 'Expected a Git commit SHA' >&2; exit 1; }
until docker info >/dev/null 2>&1; do sleep 5; done
mkdir -p /opt/finaloci
curl -fsSL "https://raw.githubusercontent.com/retr0max309/finalOci/${commit}/compose.yml" -o /opt/finaloci/compose.yml
cd /opt/finaloci
IMAGE_TAG="sha-${commit}" docker compose -f compose.yml pull
IMAGE_TAG="sha-${commit}" docker compose -f compose.yml up -d --no-build --wait
curl --fail --silent --show-error --retry 12 --retry-all-errors --retry-delay 5 http://127.0.0.1/ >/dev/null
echo "Deployed sha-${commit}"
