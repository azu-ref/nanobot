#!/bin/sh
dir="$HOME/.nanobot"
if [ -d "$dir" ] && [ ! -w "$dir" ]; then
    owner_uid=$(stat -c %u "$dir" 2>/dev/null || stat -f %u "$dir" 2>/dev/null)
    cat >&2 <<EOF
Error: $dir is not writable (owned by UID $owner_uid, running as UID $(id -u)).

Fix (pick one):
  Host:   sudo chown -R 1000:1000 ~/.nanobot
  Docker: docker run --user \$(id -u):\$(id -g) ...
  Podman: podman run --userns=keep-id ...
EOF
    exit 1
fi
# Initialize workspace from defaults if EFS is empty (first boot)
if [ ! -f "$HOME/.nanobot/config.json" ] && [ -d /app/workspace-defaults ]; then
    cp /app/workspace-defaults/* "$HOME/.nanobot/" 2>/dev/null || true
    mkdir -p "$HOME/.nanobot/sessions" "$HOME/.nanobot/memory" "$HOME/.nanobot/cron"
fi

exec nanobot "$@"
