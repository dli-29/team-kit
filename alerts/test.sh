#!/bin/sh
K="$(cd "$(dirname "$0")" && pwd)"; W=$(mktemp -d); export HOME="$W/home" PATH="$W/bin:$PATH" LOG="$W/sent"
mkdir -p "$HOME/.claude-alerts" "$W/bin"; echo test-topic > "$HOME/.claude-alerts/topic"; : > "$LOG"
printf '#!/bin/sh\necho "\\"AppleClamshellState\\" = ${LID:-No}"\n' > "$W/bin/ioreg"
printf '#!/bin/sh\ncase "$*" in *json?poll*) cat "$W/stop" 2>/dev/null;; *"-d @-"*) cat >/dev/null; echo "$*" >> "$LOG";; *) echo "$*" >> "$LOG";; esac\n' | sed "s|\$W|$W|" > "$W/bin/curl"
chmod +x "$W/bin/ioreg" "$W/bin/curl"
F=0; sent() { wc -l < "$LOG" | tr -d ' '; }
is() { [ "$2" = "$3" ] && echo "ok   $1" || { echo "FAIL $1 (want $3, got $2)"; F=1; }; }
S='{"cwd":"/x/App","session_id":"s1","message":"Claude needs your permission","last_assistant_message":"Built it"}'
echo "$S" | "$K/phone-alert.sh" stop; is "lid open: no done alert" "$(sent)" 0
echo "$S" | LID=Yes "$K/phone-alert.sh" stop; is "lid closed: done alert" "$(sent)" 1
echo "$S" | LID=Yes "$K/phone-alert.sh" notify; is "lid closed: permission alert" "$(sent)" 2
"$K/claude-nag.sh"; is "nag, lid open: nothing" "$(sent)" 2
echo "$S" | "$K/cc-state.sh" busy; is "busy file written" "$(ls "$HOME/.claude-alerts/busy")" s1
echo $$ > "$HOME/.claude-alerts/busy/s1"; LID=Yes "$K/claude-nag.sh"; is "nag, session working: nothing" "$(sent)" 2
echo "$S" | "$K/cc-state.sh" idle; is "idle removes busy file" "$(ls "$HOME/.claude-alerts/busy")" ""
echo 99999999 > "$HOME/.claude-alerts/busy/dead"; LID=Yes "$K/claude-nag.sh"; is "nag, dead session: alert 1" "$(sent)" 3
is "dead session file removed" "$(ls "$HOME/.claude-alerts/busy")" ""
for i in 2 3 4 5 6; do LID=Yes "$K/claude-nag.sh"; done; is "nag stops at 5" "$(sent)" 7
grep -q '(5/5)' "$LOG"; is "last alert says 5/5" $? 0
"$K/claude-nag.sh"; is "lid open resets count" "$(cat "$HOME/.claude-alerts/count" 2>/dev/null)" ""
echo '{"event":"message"}' > "$W/stop"; LID=Yes "$K/claude-nag.sh"; is "stop button: nothing" "$(sent)" 7
is "stop button: snooze" "$(ls "$HOME/.claude-alerts/snooze" >/dev/null 2>&1; echo $?)" 0
rm -f "$HOME/.claude-alerts/topic"; echo "$S" | LID=Yes "$K/phone-alert.sh" stop; is "no topic: nothing" "$(sent)" 7
rm -rf "$W"; exit $F
