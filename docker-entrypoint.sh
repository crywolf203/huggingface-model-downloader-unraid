#!/bin/sh
set -eu

APP_UID=1000
APP_GID=1000
CACHE_DIR="${HF_HOME:-/home/hfdownloader/.cache/huggingface}"
PLAIN_EXPORT_DIR="${EXPORT_DIR:-/exports}"

case "$CACHE_DIR" in
  /|"")
    echo "ERROR: HF_HOME must be a specific directory, not / or empty." >&2
    exit 1
    ;;
esac

case "$PLAIN_EXPORT_DIR" in
  /|"")
    echo "ERROR: EXPORT_DIR must be a specific directory, not / or empty." >&2
    exit 1
    ;;
esac

echo "Preparing Hugging Face storage..."
mkdir -p \
  "$CACHE_DIR" \
  "$CACHE_DIR/hub" \
  "$CACHE_DIR/models" \
  "$CACHE_DIR/datasets" \
  "$PLAIN_EXPORT_DIR"

# Fix only the directories needed for normal operation. This stays fast even
# after the cache contains very large models.
chown "$APP_UID:$APP_GID" \
  "$CACHE_DIR" \
  "$CACHE_DIR/hub" \
  "$CACHE_DIR/models" \
  "$CACHE_DIR/datasets" \
  "$PLAIN_EXPORT_DIR"

case "${FIX_PERMISSIONS:-false}" in
  1|true|TRUE|yes|YES)
    echo "Repairing ownership inside existing model folders. This may take a while..."
    chown -R "$APP_UID:$APP_GID" "$CACHE_DIR" "$PLAIN_EXPORT_DIR"
    ;;
esac

echo "Starting the upstream downloader as UID $APP_UID / GID $APP_GID..."
exec su-exec "$APP_UID:$APP_GID" /usr/local/bin/hfdownloader "$@"
