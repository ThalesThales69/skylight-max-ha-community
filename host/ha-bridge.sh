#!/bin/bash
set -eo pipefail
source "$(dirname "$0")/common.sh"
ENTITY="$HA_SYNC_REQUEST_ENTITY"
TOKEN="$(cat "$HA_TOKEN_FILE")"

api() {
  /usr/bin/curl -fsS --max-time 10 \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" "$@"
}

STATE="$(api "$BASE/states/$ENTITY" |
  /usr/bin/plutil -extract state raw -o - -)"

if [ "$STATE" = "on" ]; then
  launchctl kickstart "gui/$(id -u)/$SYNC_JOB_LABEL"
  api -X POST \
    -d "{\"entity_id\":\"$ENTITY\"}" \
    "$BASE/services/input_boolean/turn_off" >/dev/null
  echo "Sync requested: $(date)"
fi

"$SCRIPT_DIR/update-settings.sh" || true
