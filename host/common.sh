#!/bin/bash
# Source only your trusted local config, never place it under the web root.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SKYLIGHT_CONFIG:-$SCRIPT_DIR/config.sh}"
if [ ! -r "$CONFIG_FILE" ]; then echo "Missing configuration: $CONFIG_FILE" >&2; exit 1; fi
source "$CONFIG_FILE"
: "${HA_BASE_URL:?Set HA_BASE_URL}"
: "${HA_TOKEN_FILE:?Set HA_TOKEN_FILE}"
: "${MEDIA_DIR:?Set MEDIA_DIR}"
BASE="${HA_BASE_URL%/}/api"
