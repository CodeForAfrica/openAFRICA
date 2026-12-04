#!/usr/bin/env bash
# Install the openAFRICA global page-request cap on the dokku host.
# Run as root from a checkout of this repo:  sudo contrib/nginx/install-global-limit.sh
# Backs up the current files, installs, runs `nginx -t`, reloads.
# If `nginx -t` fails the previous files are restored and nginx is not reloaded.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
BACKUP="/root/nginx-backup-$TS"

# source -> destination
FILES=(
  "$SRC/etc-nginx-conf.d/01-cfa-global-limit.conf:/etc/nginx/conf.d/01-cfa-global-limit.conf"
  "$SRC/dokku-ckan-nginx.conf.d/cfa-global-limit.conf:/home/dokku/ckan/nginx.conf.d/cfa-global-limit.conf"
)

changed=0
for pair in "${FILES[@]}"; do
  cmp -s "${pair%%:*}" "${pair#*:}" || changed=1
done
if [ "$changed" -eq 0 ]; then
  echo "Already up to date; nothing to do."
  exit 0
fi

mkdir -p "$BACKUP"
for pair in "${FILES[@]}"; do
  dst="${pair#*:}"
  if [ -e "$dst" ]; then cp -a "$dst" "$BACKUP/$(basename "$dst")"; fi
done
echo "Backup: $BACKUP"

for pair in "${FILES[@]}"; do
  install -o root -g root -m 644 "${pair%%:*}" "${pair#*:}"
done

if nginx -t; then
  systemctl reload nginx
  echo "Installed and reloaded nginx."
else
  echo "nginx -t failed; restoring previous files." >&2
  for pair in "${FILES[@]}"; do
    dst="${pair#*:}"
    if [ -e "$BACKUP/$(basename "$dst")" ]; then
      cp -a "$BACKUP/$(basename "$dst")" "$dst"
    else
      rm -f "$dst"
    fi
  done
  exit 1
fi
