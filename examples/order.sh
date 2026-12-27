#!/usr/bin/env bash
# Footage for a voiceover, end to end. Needs curl and jq, and LAYRO_TOKEN in the environment.
#   ./order.sh voiceover.mp3
set -euo pipefail

FILE="${1:?usage: order.sh <voiceover file>}"
API="https://app.layro.ai/api/v1"
AUTH=(-H "Authorization: Bearer ${LAYRO_TOKEN:?set LAYRO_TOKEN first}")

call() {  # call <tool> <json>
  curl -sS -X POST "$API/tools/$1" "${AUTH[@]}" -H "Content-Type: application/json" -d "$2"
}
# Stop with the answer's own words when it is a refusal.
ok() { jq -e 'if .ok then . else (.text + "\n" | halt_error(1)) end'; }

echo "Sending $FILE…"
NAME=$(jq -rn --arg name "$(basename "$FILE")" '$name | @uri')
RECORDING=$(curl -sS -X POST "$API/recordings?name=$NAME" \
  "${AUTH[@]}" -H "Content-Type: application/octet-stream" --data-binary @"$FILE" \
  | ok | jq -r .data.recording)

PRICE=$(call recording_price "{\"recording\": \"$RECORDING\"}" | ok)
echo "Price: $(jq -r .data.price <<<"$PRICE") credits. Balance: $(jq -r .data.balance <<<"$PRICE")."
if [ "$(jq -r .data.short <<<"$PRICE")" != "0" ]; then
  jq -r .data.top_up <<<"$PRICE"; exit 1
fi
read -r -p "Place the order? [y/N] " yes
[ "$yes" = "y" ] || { echo "Nothing was ordered."; exit 0; }

# This call spends credits. The request_id makes a repeated call start nothing twice.
ID=$(call recording_order "{\"recording\": \"$RECORDING\", \"request_id\": \"$(date +%s)-$RANDOM\"}" \
  | ok | jq -r .data.id)
echo "Order placed: project $ID"

while :; do
  STATUS=$(call project_status "{\"id\": \"$ID\", \"wait_seconds\": 45}" | ok)
  STATE=$(jq -r .data.state <<<"$STATUS")
  echo "$STATE  $(jq -r '.data.line // ""' <<<"$STATUS")"
  case "$STATE" in running|waiting) [ "$(jq -r .data.needs_person <<<"$STATUS")" = "true" ] && break ;; *) break ;; esac
done

if [ "$STATE" != "done" ]; then
  echo "Next: $(jq -r .data.next <<<"$STATUS")"; exit 1
fi
URL=$(jq -r '.data.downloads[] | select(.kind == "premiere") | .url' <<<"$STATUS")
curl -sSL -o layro-project.zip "$URL"
echo "Saved layro-project.zip"
