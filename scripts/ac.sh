#!/bin/sh
# /town: open your town in the browser. The key travels after the # sign, which browsers never send to
# the server; the page saves it and removes it from the address bar.
CONF="${MEANWHILE_CONFIG:-$HOME/.config/meanwhile/town}"
if [ ! -r "$CONF" ]; then
  echo "No town is connected on this computer yet. Found one at https://meanwhile.gripe/town.html and run the line it gives you."
  exit 0
fi
KEY=$(sed -n 's/^key=//p' "$CONF" | head -n1); SERVER=$(sed -n 's/^server=//p' "$CONF" | head -n1)
URL="$SERVER/town.html#key=$KEY"
for o in xdg-open open; do command -v $o >/dev/null 2>&1 && { $o "$URL" >/dev/null 2>&1 & echo "Opening your town in the browser."; exit 0; }; done
echo "Open your town: $SERVER/town.html (on this browser for the first time? use the link from 'Connect Claude Code' on that page)"
