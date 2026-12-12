#!/usr/bin/env bash
set -euo pipefail

LINK_DIR="/var/log/ceph-rgw-containers"
NAME_FILTER='ceph-ffb96bda-6a16-11f1-8591-08f1ea90d8b4-rgw-'

mkdir -p "$LINK_DIR"

find "$LINK_DIR" -maxdepth 1 -type l -delete

docker ps --filter "name=${NAME_FILTER}" -q | while read -r short_id; do
  [ -n "$short_id" ] || continue

  full_id="$(docker inspect --format '{{.Id}}' "$short_id")"
  name="$(docker inspect --format '{{.Name}}' "$short_id" | sed 's#^/##')"

  source_log="/var/lib/docker/containers/${full_id}/${full_id}-json.log"
  target_link="${LINK_DIR}/${name}.log"

  if [ -f "$source_log" ]; then
    ln -sfn "$source_log" "$target_link"
  else
    echo "WARNING: Docker JSON log not found: $source_log" >&2
  fi
done
