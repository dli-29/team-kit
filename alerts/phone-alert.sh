#!/bin/sh
T=$(cat "$HOME/.claude-alerts/topic" 2>/dev/null); [ -n "$T" ] || exit 0
ioreg -r -k AppleClamshellState -d 1 | grep -q '"AppleClamshellState" = Yes' || exit 0
jq -r --arg e "$1" '(.cwd|split("/")|last) + ": " + (if $e == "stop" then ((.last_assistant_message // "Done") | .[0:180]) else (.message // "Needs you") end)' \
  | curl -s -m 5 -H "Title: Claude Code" -H "Tags: warning" -d @- "https://ntfy.sh/$T" >/dev/null
exit 0
