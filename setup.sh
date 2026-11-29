#!/bin/bash
set -u

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
VAULT="$HOME/Team Vault"
DAY="$(date +%Y-%m-%d)"
MODE=full
case "${1:-}" in
  "") ;;
  --check) MODE=check ;;
  --config-only) MODE=config ;;
  --api-key) MODE=key ;;
  --alerts) MODE=alerts ;;
  *) echo "Usage: bash setup.sh [--check | --config-only | --api-key | --alerts]"; exit 2 ;;
esac
WIN=0
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) WIN=1 ;; esac
jq() { command jq -b "$@"; }
P() { if [ "$WIN" = 1 ]; then cygpath -m "$1"; else printf '%s' "$1"; fi; }

FORMULAS="git gh node uv jq rtk supabase/tap/supabase"
NPM_PKGS="vercel:vercel typescript:tsc typescript-language-server:typescript-language-server"
CASKS="cmux:cmux obsidian:Obsidian raycast:Raycast claude:Claude"
QUILL_DMG="https://github.com/dli-29/quill/releases/latest/download/Quill.dmg"
MARKETS="anthropics/claude-plugins-official pbakaus/impeccable Owl-Listener/designer-skills higgsfield-ai/skills https://github.com/affaan-m/ECC.git"
PLUGINS_ON="superpowers@claude-plugins-official frontend-design@claude-plugins-official context7@claude-plugins-official playwright@claude-plugins-official vercel@claude-plugins-official supabase@anthropic-plugin-directory typescript-lsp@claude-plugins-official firecrawl@claude-plugins-official impeccable@impeccable ui-design@designer-skills interaction-design@designer-skills visual-critique@designer-skills"
PLUGINS_OFF="ecc@ecc higgsfield@higgsfield greptile@claude-plugins-official linear@claude-plugins-official"
SKILLS="interview long-running-agent new-hackathon motion-design"
KEY_ITEM="claude-code-team-key"
KEY_CMD="security find-generic-password -a \"\$USER\" -s $KEY_ITEM -w"
TOOLS="git gh node uv jq rtk supabase vercel typescript-language-server claude graphify claude-to-vault"
ALERTS="$HOME/.claude-alerts"
AGENT="com.teamkit.claude-alerts"
WINGET="Git.Git GitHub.cli OpenJS.NodeJS.LTS astral-sh.uv jqlang.jq Python.Python.3.13 Obsidian.Obsidian Anthropic.Claude"
WIN_APPS="Obsidian.Obsidian:Obsidian Anthropic.Claude:Claude"
RTK_ZIP="https://github.com/rtk-ai/rtk/releases/latest/download/rtk-oss-x86_64-pc-windows-msvc.zip"
KEY_FILE="$HOME/.claude-team-key"
if [ "$WIN" = 1 ]; then
  KEY_CMD="powershell -NoProfile -Command \"[Net.NetworkCredential]::new('', (Get-Content -LiteralPath '$(P "$KEY_FILE")' | ConvertTo-SecureString)).Password\""
  TOOLS="${TOOLS/supabase /}"
fi

FAIL=0
ok() { printf '\033[32m  OK  \033[0m %s\n' "$1"; }
bad() { printf '\033[31m  MISS\033[0m %s\n' "$1"; FAIL=1; }
note() { printf '\033[33m  NOTE\033[0m %s\n' "$1"; }
step() { printf '\n\033[1m%s\033[0m\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"

install_brew() {
  step "Homebrew"
  if ! have brew; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null || echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
  grep -q '.local/bin' "$HOME/.zshrc" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
  for f in $FORMULAS; do
    have "${f##*/}" || brew install "$f"
  done
  for pair in $CASKS; do
    app="${pair#*:}"; app="${app//_/ }"
    [ -d "/Applications/$app.app" ] || brew install --cask "${pair%%:*}"
  done
  for pair in $NPM_PKGS; do
    have "${pair#*:}" || npm install -g "${pair%%:*}"
  done
}

refresh_path() {
  local p
  p="$(powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('Path','User') + ';' + [Environment]::GetEnvironmentVariable('Path','Machine')" | tr -d '\r')"
  export PATH="$HOME/.local/bin:$PATH:$(cygpath -p "$p")"
}

install_win() {
  step "Windows apps and tools"
  for id in $WINGET; do
    winget list --id "$id" -e >/dev/null 2>&1 \
      || winget install --id "$id" -e --silent --accept-source-agreements --accept-package-agreements \
      || note "winget could not install $id. Install it by hand, then run this script again."
  done
  refresh_path
  mkdir -p "$HOME/.local/bin"
  grep -q '.local/bin' "$HOME/.bashrc" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
  if ! have rtk; then
    local z; z="$(mktemp -d)"
    curl -fsSL -o "$z/rtk.zip" "$RTK_ZIP" \
      && powershell -NoProfile -Command "Expand-Archive -Force '$(P "$z/rtk.zip")' '$(P "$z")'" \
      && find "$z" -name rtk.exe -exec cp {} "$HOME/.local/bin/" \; \
      || note "RTK download failed. Get it from https://github.com/rtk-ai/rtk/releases"
  fi
  for pair in $NPM_PKGS; do
    have "${pair#*:}" || npm install -g "${pair%%:*}"
  done
}

install_quill() {
  step "Quill"
  [ -d /Applications/Quill.app ] && return
  local dmg mnt
  dmg="$(mktemp -d)/Quill.dmg"
  curl -fsSL -o "$dmg" "$QUILL_DMG" || { note "Quill download failed. Get it from https://github.com/dli-29/quill/releases"; return; }
  mnt="$(hdiutil attach -nobrowse -noautoopen "$dmg" 2>/dev/null | awk -F'\t' '/\/Volumes\//{print $NF}')"
  ditto "$mnt/Quill.app" /Applications/Quill.app
  hdiutil detach -quiet "$mnt"
  xattr -dr com.apple.quarantine /Applications/Quill.app
}

install_cli() {
  step "Claude Code, Graphify, RTK"
  if ! have claude; then
    if [ "$WIN" = 1 ]; then powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://claude.ai/install.ps1 | iex"
    else curl -fsSL https://claude.ai/install.sh | bash; fi
  fi
  have graphify || { uv tool install graphifyy && graphify install; }
  [ -f "$CFG/RTK.md" ] || rtk init -g --auto-patch
  gh auth status >/dev/null 2>&1 || gh auth login --web --git-protocol https
}

install_config() {
  step "Settings, skills, plugins"
  mkdir -p "$CFG/skills" "$CFG/backups" "$HOME/.local/bin" "$VAULT"

  for s in $SKILLS; do
    t="$CFG/skills/$s"
    if [ -e "$t" ] && [ ! -L "$t" ]; then
      mkdir -p "$CFG/backups/skills-$DAY"
      mv "$t" "$CFG/backups/skills-$DAY/"
    fi
    if [ "$WIN" = 1 ]; then
      [ -L "$t" ] && rm -f "$t"
      [ -e "$t" ] || cmd //c mklink /J "$(cygpath -w "$t")" "$(cygpath -w "$KIT/skills/$s")" >/dev/null
    else
      ln -sfn "$KIT/skills/$s" "$t"
    fi
  done

  cp "$KIT/templates/statusline.sh" "$CFG/statusline.sh"
  if [ "$WIN" = 1 ]; then
    printf '#!/bin/sh\nexec python -X utf8 -I "%s" "$@"\n' "$KIT/bin/claude-to-vault" > "$HOME/.local/bin/claude-to-vault"
    chmod 755 "$HOME/.local/bin/claude-to-vault"
  else
    install -m 755 "$KIT/bin/claude-to-vault" "$HOME/.local/bin/claude-to-vault"
  fi
  if ! grep -q "^# About me" "$CFG/CLAUDE.md" 2>/dev/null; then
    { cat "$KIT/templates/CLAUDE.md"; [ -f "$CFG/CLAUDE.md" ] && { echo; cat "$CFG/CLAUDE.md"; }; } > "$CFG/CLAUDE.md.new"
    mv "$CFG/CLAUDE.md.new" "$CFG/CLAUDE.md"
  fi

  if have claude; then
    for m in $MARKETS; do claude plugin marketplace add "$m" >/dev/null 2>&1; done
    for p in $PLUGINS_ON $PLUGINS_OFF; do
      claude plugin list --json 2>/dev/null | jq -e --arg p "$p" 'any(.[]; .id == $p)' >/dev/null \
        || claude plugin install "$p" --scope user >/dev/null 2>&1 \
        || note "Could not install $p. Install it inside Claude with /plugin."
    done
    claude mcp get agentation >/dev/null 2>&1 \
      || claude mcp add --scope user agentation -- npx -y agentation-mcp server >/dev/null
  else
    note "Claude Code is missing, so plugins were skipped. Run this script again after you install it."
  fi

  tpl="$(jq --arg h "$(P "$HOME")" --arg c "$(P "$CFG")" --arg k "$(P "$KIT")" --argjson win "$WIN" --arg u "${USER:-${USERNAME:-}}" \
    'walk(if type == "string" then gsub("__HOME__"; $h) | gsub("__CFG__"; $c) | gsub("__KIT__"; $k) else . end)
     | if $win == 1 then
         .hooks |= (with_entries(.value |= map(select(tostring | contains("/alerts/") | not))) | with_entries(select(.value | length > 0)))
         | .env.USER = $u
       else . end' \
    "$KIT/templates/settings.json")"
  if [ -f "$CFG/settings.json" ]; then
    bak="$CFG/backups/settings.json.$DAY.$$"
    cp "$CFG/settings.json" "$bak"
    if jq -s '.[0] as $u | .[1] as $t | ($u * $t)
        | .permissions.deny = ((($u.permissions.deny // []) + ($t.permissions.deny // [])) | unique)
        | .permissions.additionalDirectories = ((($u.permissions.additionalDirectories // []) + ($t.permissions.additionalDirectories // [])) | unique)
        | .hooks = (reduce ((($u.hooks // {}) | to_entries[]), (($t.hooks // {}) | to_entries[])) as $e ({}; .[$e.key] = ((.[$e.key] // []) + $e.value | unique)))' \
        "$CFG/settings.json" <(printf '%s' "$tpl") > "$CFG/settings.json.new"; then
      mv "$CFG/settings.json.new" "$CFG/settings.json"
      note "Merged the team settings into $CFG/settings.json. Your old file is at $bak"
    else
      rm -f "$CFG/settings.json.new"
      bad "Could not merge settings.json (is it valid JSON?). Nothing changed."
    fi
  else
    printf '%s\n' "$tpl" > "$CFG/settings.json"
  fi
}

install_alerts() {
  step "Phone alerts"
  mkdir -p "$ALERTS/busy" "$HOME/Library/LaunchAgents"
  [ -s "$ALERTS/topic" ] || echo "cc-$(openssl rand -hex 12)" > "$ALERTS/topic"
  chmod 600 "$ALERTS/topic"
  local plist="$HOME/Library/LaunchAgents/$AGENT.plist"
  cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$AGENT</string>
<key>ProgramArguments</key><array><string>/bin/sh</string><string>$KIT/alerts/claude-nag.sh</string></array>
<key>StartInterval</key><integer>120</integer>
<key>RunAtLoad</key><true/>
<key>StandardErrorPath</key><string>$ALERTS/error.log</string>
</dict></plist>
EOF
  launchctl bootout "gui/$(id -u)/$AGENT" >/dev/null 2>&1
  launchctl bootstrap "gui/$(id -u)" "$plist" || bad "The phone alert job did not start. Run: bash \"$KIT/setup.sh\" --alerts"
  note "Your phone alert topic: $(cat "$ALERTS/topic")"
  note "On your iPhone: install ntfy, tap +, paste the topic, tap Subscribe. Keep the topic private."
}

alerts_test() {
  curl -s -m 10 -o /dev/null -H "Title: Claude Code" -H "Tags: warning" \
    -d "Phone alerts work. You get alerts only when your Mac lid is closed." "https://ntfy.sh/$(cat "$ALERTS/topic")" \
    && ok "Test alert sent. Check your phone." || bad "Test alert failed. Check your internet connection."
}

set_key() {
  step "Claude API key"
  if [ "$WIN" = 1 ]; then
    local k
    read -rsp "Paste the API key from Dylan's private message, then press Enter (nothing shows): " k; echo
    [ -n "$k" ] && printf '%s' "$k" | powershell -NoProfile -Command "\$input | ConvertTo-SecureString -AsPlainText -Force | ConvertFrom-SecureString | Set-Content -LiteralPath '$(P "$KEY_FILE")'" \
      || { unset k; bad "The key was not saved. Run: bash \"$KIT/setup.sh\" --api-key"; return; }
    unset k
  else
  echo "Paste the API key from Dylan's private message, press Return, then paste it again."
  echo "Nothing shows while you paste."
  security add-generic-password -U -a "$USER" -s "$KEY_ITEM" -w || { bad "The key was not saved. Run: bash \"$KIT/setup.sh\" --api-key"; return; }
  fi
  mkdir -p "$CFG"
  [ -f "$CFG/settings.json" ] || echo '{}' > "$CFG/settings.json"
  jq --arg c "$KEY_CMD" '.apiKeyHelper = $c' "$CFG/settings.json" > "$CFG/settings.json.new" \
    && mv "$CFG/settings.json.new" "$CFG/settings.json" && ok "Key saved and encrypted for your account. Claude Code reads it from there."
}

auth_status() { claude auth status 2>/dev/null | jq -r 'if .loggedIn then .authMethod else "none" end' 2>/dev/null; }

check() {
  step "Check"
  [ "$WIN" = 1 ] && refresh_path
  for t in $TOOLS; do have "$t" && ok "$t" || bad "$t is not installed"; done
  if [ "$WIN" = 1 ]; then
    for pair in $WIN_APPS; do
      winget list --id "${pair%%:*}" -e >/dev/null 2>&1 && ok "${pair#*:} app" || bad "${pair#*:} app is not installed (run: bash \"$KIT/setup.sh\")"
    done
  else
    for pair in $CASKS; do
      app="${pair#*:}"; app="${app//_/ }"
      [ -d "/Applications/$app.app" ] && ok "$app app" || bad "$app app is not installed"
    done
    [ -d /Applications/Quill.app ] && ok "Quill app" || bad "Quill app is not installed (run: bash \"$KIT/setup.sh\")"
  fi
  gh auth status >/dev/null 2>&1 && ok "GitHub login" || bad "GitHub login (run: gh auth login)"
  jq -e . "$CFG/settings.json" >/dev/null 2>&1 && ok "settings.json" || bad "settings.json is missing or broken"
  for s in $SKILLS; do [ -f "$CFG/skills/$s/SKILL.md" ] && ok "skill /$s" || bad "skill /$s"; done
  if have claude; then
    list="$(claude plugin list --json 2>/dev/null)"
    for p in $PLUGINS_ON; do
      printf '%s' "$list" | jq -e --arg p "$p" 'any(.[]; .id == $p and .enabled)' >/dev/null && ok "plugin $p (on)" || bad "plugin $p is not installed or is off"
    done
    for p in $PLUGINS_OFF; do
      printf '%s' "$list" | jq -e --arg p "$p" 'any(.[]; .id == $p)' >/dev/null && ok "plugin $p (installed, off by default)" || bad "plugin $p is not installed"
    done
    claude mcp get agentation >/dev/null 2>&1 && ok "MCP agentation" || bad "MCP agentation"
    a="$(auth_status)"
    if [ "$a" = api_key_helper ]; then
      { if [ "$WIN" = 1 ]; then [ -s "$KEY_FILE" ]; else security find-generic-password -a "$USER" -s "$KEY_ITEM" >/dev/null 2>&1; fi; } && ok "Claude login (team API key)" || bad "Claude API key is missing (run: bash \"$KIT/setup.sh\" --api-key)"
    elif [ -n "$a" ] && [ "$a" != none ]; then ok "Claude login ($a)"
    else bad "Claude login (run: bash \"$KIT/setup.sh\" --api-key)"
    fi
  fi
  [ -d "$VAULT/.obsidian" ] && ok "Team Vault is open in Obsidian" || bad "Team Vault: open $VAULT in Obsidian and connect Sync"
  grep -q "FILL IN" "$CFG/CLAUDE.md" 2>/dev/null && bad "CLAUDE.md: fill in the About me part ($CFG/CLAUDE.md)" || ok "CLAUDE.md"
  if [ "$WIN" = 1 ]; then
    note "Phone alerts work only on a Mac, so Windows skips them."
  elif [ -s "$ALERTS/topic" ] && launchctl print "gui/$(id -u)/$AGENT" >/dev/null 2>&1 \
      && jq -e '.hooks.Stop | tostring | contains("alerts/phone-alert.sh")' "$CFG/settings.json" >/dev/null 2>&1; then
    ok "Phone alerts (topic: $(cat "$ALERTS/topic"))"
  else
    bad "Phone alerts (run: bash \"$KIT/setup.sh\" --config-only)"
  fi
  echo
  [ "$FAIL" = 0 ] && echo "All done. Your setup matches the team." || echo "Fix each MISS line, then run: bash \"$KIT/setup.sh\" --check"
}

case "$MODE" in
  full)
    if [ "$WIN" = 1 ]; then install_win; else install_brew; install_quill; fi
    install_cli; install_config
    [ "$WIN" = 1 ] || install_alerts
    [ "$(auth_status)" = none ] && set_key
    check ;;
  config) install_config; [ "$WIN" = 1 ] || install_alerts; check ;;
  alerts) if [ "$WIN" = 1 ]; then note "Phone alerts work only on a Mac."; else install_alerts; alerts_test; fi ;;
  check) check ;;
  key) set_key ;;
esac
exit "$FAIL"
