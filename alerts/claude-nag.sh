#!/bin/sh
N="$HOME/.claude-alerts"; mkdir -p "$N/busy"
T=$(cat "$N/topic" 2>/dev/null); [ -n "$T" ] || exit 0
T="https://ntfy.sh/$T"
if ! ioreg -r -k AppleClamshellState -d 1 | grep -q '"AppleClamshellState" = Yes'; then
  date +%s > "$N/opened"; rm -f "$N/snooze" "$N/count"; exit 0
fi
[ -f "$N/snooze" ] && exit 0
since=$(cat "$N/opened" 2>/dev/null || echo 10m)
curl -s -m 10 "$T-stop/json?poll=1&since=$since" | grep -q '"event":"message"' && { touch "$N/snooze"; exit 0; }
for f in "$N"/busy/*; do
  [ -f "$f" ] || continue
  kill -0 "$(cat "$f")" 2>/dev/null && { rm -f "$N/count"; exit 0; }
  rm -f "$f"
done
c=$(( $(cat "$N/count" 2>/dev/null || echo 0) + 1 ))
[ "$c" -gt 5 ] && exit 0
echo "$c" > "$N/count"
[ "$c" -eq 5 ] && last=" This is the last alert." || last=""
curl -s -m 10 -H "Title: Mac is awake for nothing ($c/5)" -H "Tags: warning" -H "Priority: high" \
  -H "Actions: http, Stop alerts, $T-stop, method=POST, body=stop, clear=true" \
  -d "Lid closed and no Claude Code task is running. Put the Mac to sleep, or hold this alert and tap Stop alerts.$last" "$T" >/dev/null
exit 0
