#!/bin/bash
jq() { command jq -b "$@"; }
input=$(cat)
settings="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
nb=$' '

read -r dir model effort mid size used pct <<<"$(echo "$input" | jq -r --arg h "$HOME" --arg nb "$nb" '[
  (.workspace.current_dir // .cwd // "" | sub("^" + $h; "~") | gsub(" "; $nb)),
  (.model.display_name // "?" | gsub(" "; $nb)),
  (.effort.level // "-"),
  (.model.id // "none"),
  (.context_window.context_window_size // 0),
  ((.context_window.current_usage // {}) | ((.input_tokens // 0) + (.cache_creation_input_tokens // 0) + (.cache_read_input_tokens // 0))),
  (.context_window.used_percentage // 0)
] | @tsv')"

limit=$(jq -r --arg m "$mid" '.modelSettings[$m].autoCompactWindow // .autoCompactWindow // empty' "$settings" 2>/dev/null)
[ -z "$limit" ] && limit=$size
[ "$used" -eq 0 ] 2>/dev/null && used=$(( ${pct%.*} * size / 100 ))

k() { [ "$1" -ge 1000 ] && echo "$(( $1 / 1000 ))K" || echo "$1"; }

sep=$'\033[2m  ·  \033[0m'
m="${model//$nb/ }"
[ "$effort" != "-" ] && m+=" | $effort"
out=$'\033[36m'"${dir//$nb/ }"$'\033[0m'"$sep"$'\033[35m'"$m"$'\033[0m'

if [ "$limit" -gt 0 ] 2>/dev/null; then
  p=$(( used * 100 / limit ))
  if [ "$p" -ge 75 ]; then c=31; elif [ "$p" -ge 50 ]; then c=33; else c=32; fi
  out+="$sep"$'\033['"${c}m""Context: $(k "$used")/$(k "$limit") | ${p}%"$'\033[0m'
fi

d=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
if br=$(git -C "$d" --no-optional-locks symbolic-ref --short -q HEAD 2>/dev/null) && [ -n "$br" ]; then
  out+="$sep"$'\033[34m'"Branch: $br"$'\033[0m'
fi

printf '%s' "$out"
