#!/bin/bash

source "$(dirname "$0")/common.sh"
TOKEN="$(cat "$HA_TOKEN_FILE")" || exit 1

status() {
  /usr/bin/curl -fsS --max-time 5 \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"entity_id\":\"$HA_SYNC_STATUS_ENTITY\",\"value\":\"$1\"}" \
    "$BASE/services/input_text/set_value" >/dev/null
}

status "Synchronizing..." || true

if /bin/bash "$SCRIPT_DIR/sync-media.sh"; then
  COUNT=$(wc -l < "$MEDIA_DIR/media-list.txt" | tr -d ' ')
  status "Complete | $COUNT media | $(date '+%b %d %I:%M:%S %p')" || true
else
  status "FAILED | $(date '+%b %d %I:%M:%S %p')" || true
  exit 1
fi
