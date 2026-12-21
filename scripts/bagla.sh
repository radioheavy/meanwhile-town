#!/bin/sh
# Connect this computer's Claude Code to your town: sh bagla.sh <town key> [server]
KEY="$1"; SERVER="${2:-https://meanwhile.gripe}"
case "$KEY" in mw_*) ;; *) echo "Usage: sh bagla.sh mw_yourkey [server]"; exit 1 ;; esac
DIR="${MEANWHILE_CONFIG_DIR:-$HOME/.config/meanwhile}"
mkdir -p "$DIR" && umask 077 && printf 'key=%s\nserver=%s\n' "$KEY" "$SERVER" > "$DIR/town"
if curl -s -m 5 -f -H "Authorization: Bearer $KEY" "$SERVER/api/me" >/dev/null; then
  echo "Connected. From now on, while Claude works, your town grows."
else
  echo "Saved, but the server did not recognise this key yet ($SERVER)."
fi
