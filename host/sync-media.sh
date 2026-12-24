#!/bin/bash
set -eo pipefail

source "$(dirname "$0")/common.sh"
MEDIA="$MEDIA_DIR"
ROOT="$DRIVE_ROOT_FOLDER_ID"
REMOTE="$RCLONE_REMOTE"
: "${ROOT:?Set DRIVE_ROOT_FOLDER_ID}"
: "${REMOTE:?Set RCLONE_REMOTE}"
mkdir -p "$MEDIA"
FILTER='*.{jpeg,jpg,png,mov,mp4,JPEG,JPG,PNG,MOV,MP4}'
RCLONE="$RCLONE_BIN"

"$RCLONE" copy "$REMOTE" "$MEDIA" \
  --drive-root-folder-id "$ROOT" \
  --max-depth 1 \
  --include "$FILTER" \
  --log-file "$SCRIPT_DIR/sync.log" \
  --log-level INFO

"$RCLONE" lsf "$REMOTE" \
  --drive-root-folder-id "$ROOT" \
  --max-depth 1 \
  --files-only \
  --include "$FILTER" \
  > "$MEDIA/media-list.tmp"

mv "$MEDIA/media-list.tmp" "$MEDIA/media-list.txt"

echo "Sync completed: $(date)"
echo "Active media: $(wc -l < "$MEDIA/media-list.txt")"
