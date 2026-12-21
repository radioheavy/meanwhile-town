#!/bin/sh
# Runs in the background after each step: sends the signal, then turns the server's answer into at most
# one short note for the next step to show. Also checks the world's size now and then for milestones.
SERVER="$1"; KEY="$2"; KIND="$3"; STATE="$4"
AGES="Camp Village Stone_Village Medieval Town Industrial City Modern Metropolis Digital AI_Age Orbit"
MONS="Totem Windmill Stone_fountain Castle_keep Clock_tower Steam_works City_hall Stadium Skyscraper Data_center GPU_tower Space_elevator"
nth() { echo "$2" | tr ' ' '\n' | sed -n "${1}p" | tr '_' ' '; }

R=$(curl -s -m 6 -X POST "$SERVER/api/signal" -H "Authorization: Bearer $KEY" -H 'content-type: application/json' --data "{\"kind\":\"$KIND\"}")
MSG=""
AGE=$(printf '%s' "$R" | grep -o '"k":"age","age":[0-9]*' | grep -o '[0-9]*$')
MON=$(printf '%s' "$R" | grep -o '"k":"monument","age":[0-9]*' | grep -o '[0-9]*$')
if [ -n "$AGE" ]; then MSG="meanwhile: the $(nth "$MON" "$MONS") stands. Your town enters the $(nth "$AGE" "$AGES") age."
elif [ -n "$MON" ]; then MSG="meanwhile: the $(nth "$MON" "$MONS") stands. Your town has finished all twelve ages."
elif printf '%s' "$R" | grep -q '"k":"built"[^}]*"first":true'; then MSG="meanwhile: your first edit put up your first house. Keep working and your town keeps growing."
elif printf '%s' "$R" | grep -q '"k":"built"[^}]*"grow":true'; then MSG="meanwhile: a building in your town got a new floor."
elif printf '%s' "$R" | grep -q '"k":"built"'; then MSG="meanwhile: tests passed, a new building is finished in your town."
fi

# the world's size, at most every 20 minutes: 10, 100, 1000 … towns
STAMP="$STATE/world"; NOW=$(date +%s); LAST=$(sed -n 1p "$STAMP" 2>/dev/null); SEEN=$(sed -n 2p "$STAMP" 2>/dev/null)
if [ -z "$MSG" ] && [ $((NOW - ${LAST:-0})) -gt 1200 ]; then
  N=$(curl -s -m 6 "$SERVER/api/world" | grep -o '"towns":[0-9]*' | grep -o '[0-9]*$')
  if [ -n "$N" ]; then
    for M in 10 100 1000 10000 100000; do
      if [ "$N" -ge "$M" ] && [ "${SEEN:-$N}" -lt "$M" ]; then MSG="meanwhile: the map just passed $M towns."; fi
    done
    printf '%s\n%s\n' "$NOW" "$N" > "$STAMP"
  fi
fi
[ -n "$MSG" ] && printf '%s' "$MSG" > "$STATE/note"
exit 0
