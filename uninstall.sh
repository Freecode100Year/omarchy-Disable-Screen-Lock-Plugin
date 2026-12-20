#!/bin/bash
# Put back what install.sh changed: the idle screensaver and lock timeouts,
# lock before sleep, lock on lid close, and the Colored Pencils screensaver.
set -euo pipefail

name=omarchy-disable-screen-lock-plugin
shell_json="$HOME/.config/omarchy/shell.json"
bindings="$HOME/.config/hypr/bindings.lua"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/$name"
state="$state_dir/state.json"
begin="-- >>> $name >>>"
end="-- <<< $name <<<"

say() { printf '%s\n' "$*"; }
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

command -v jq >/dev/null || fail "jq is required."
unit_exists() { systemctl --user cat "$1" >/dev/null 2>&1; }

strip_block() {
  [[ -f $bindings ]] || return 0
  awk -v b="$begin" -v e="$end" '
    $0 == b { skip = 1; if (held) held = 0; next }
    skip { if ($0 == e) skip = 0; next }
    { if (held) print ""; held = 0 }
    /^$/ { held = 1; next }
    { print }
    END { if (held) print "" }
  ' "$bindings" >"$bindings.tmp.$$" && mv "$bindings.tmp.$$" "$bindings"
}

# Without a record, fall back to Omarchy's defaults.
if [[ -f $state ]]; then
  screensaver=$(jq '.screensaver' "$state")
  lock=$(jq '.lock' "$state")
  sleep_lock=$(jq -r '.sleepLock' "$state")
  colored_pencils=$(jq -r '.coloredPencils' "$state")
else
  say "No record of the original settings; restoring Omarchy's defaults."
  screensaver=null lock=null sleep_lock=enabled colored_pencils=""
fi

# 1. Idle timeouts: the recorded values, or Omarchy's defaults where the
#    setting was not in shell.json before.
if [[ -f $shell_json ]]; then
  tmp=$(mktemp "$shell_json.XXXXXX")
  jq --argjson s "$screensaver" --argjson l "$lock" '
    (if $s == null then del(.idle.screensaver) else .idle.screensaver = $s end)
    | (if $l == null then del(.idle.lock) else .idle.lock = $l end)
    | if .idle == {} then del(.idle) else . end
  ' "$shell_json" >"$tmp" && mv "$tmp" "$shell_json"
  say "Idle screensaver: ${screensaver/null/Omarchy default}, idle lock: ${lock/null/Omarchy default}"
fi

# 2. Lock before sleep.
if [[ $sleep_lock != masked ]] && [[ -L $HOME/.config/systemd/user/omarchy-sleep-lock.service ]]; then
  systemctl --user unmask omarchy-sleep-lock.service >/dev/null 2>&1
  if unit_exists omarchy-sleep-lock.service; then
    systemctl --user start omarchy-sleep-lock.service >/dev/null 2>&1 || true
  fi
  say "Lock before sleep: back on"
fi

# 3. Lid close.
if [[ -f $bindings ]] && grep -qxF -- "$begin" "$bindings"; then
  strip_block
  if command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null
  fi
  say "Lock on lid close: back on"
fi

# 4. The Colored Pencils screensaver, if install.sh turned it off.
if [[ $colored_pencils == enabled ]] && unit_exists colored-pencils-screensaver.service; then
  systemctl --user enable --now colored-pencils-screensaver.service >/dev/null 2>&1
  say "Colored Pencils screensaver: back on"
fi

rm -f "$state"
say ""
say "Done. Backups of the original files stay in $state_dir."
