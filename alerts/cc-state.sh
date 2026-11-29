#!/bin/sh
D="$HOME/.claude-alerts/busy"; mkdir -p "$D"
id=$(jq -r '.session_id // empty'); [ -n "$id" ] || exit 0
if [ "$1" = busy ]; then
  p=$PPID
  while [ "${p:-0}" -gt 1 ] && [ "$(basename "$(ps -o comm= -p "$p" 2>/dev/null)" 2>/dev/null)" != claude ]; do p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' '); done
  [ "${p:-0}" -gt 1 ] || p=$PPID
  echo "$p" > "$D/$id"
else
  rm -f "$D/$id"
fi
exit 0
