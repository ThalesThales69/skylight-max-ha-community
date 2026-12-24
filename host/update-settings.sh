#!/bin/bash
set -eo pipefail

source "$(dirname "$0")/common.sh"
TOKEN="$(cat "$HA_TOKEN_FILE")"
MEDIA="$MEDIA_DIR"

get_setting() {
  /usr/bin/curl -fsS --max-time 5 \
    -H "Authorization: Bearer $TOKEN" \
    "$BASE/states/$1" |
    /usr/bin/plutil -extract state raw -o - -
}

PHOTO=$(get_setting "$HA_PHOTO_DURATION_ENTITY")
FADE=$(get_setting "$HA_FADE_DURATION_ENTITY")

if ! [[ "$PHOTO" =~ ^[0-9]+([.][0-9]+)?$ && "$FADE" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
  echo "Invalid HA setting; preserving prior settings" >&2
  exit 1
fi
printf '{"photoSeconds":%s,"fadeSeconds":%s}\n' \
  "$PHOTO" "$FADE" > "$MEDIA/settings.json.tmp"

mv "$MEDIA/settings.json.tmp" "$MEDIA/settings.json"
