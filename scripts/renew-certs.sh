#!/usr/bin/env bash
# Renew the Let's Encrypt certificates and make nginx pick them up. Run by cron on
# the VPS, see "TLS certificates" in README.md.
#
# Usage: scripts/renew-certs.sh [certbot renew options, e.g. --dry-run]
set -euo pipefail
cd "$(dirname "$0")/.."

# cron starts jobs with a minimal PATH.
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"

COMPOSE="docker compose -f docker-compose.yml -f docker-compose.prod.yml"

echo "==> $(date '+%F %T') Renewing certificates"
# Don't abort on failure yet: if only one of the certs fails, nginx still has to
# load the other one.
STATUS=0
$COMPOSE run --rm -T certbot renew --webroot -w /var/www/certbot "$@" || STATUS=$?

# nginx keeps certificates in memory until it's reloaded. Harmless if nothing changed.
$COMPOSE exec -T nginx sh -c "nginx -t && nginx -s reload"

exit "$STATUS"
