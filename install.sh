#!/bin/bash
# Turn off Omarchy's screensaver and every automatic screen lock:
# idle screensaver, idle lock, lock before sleep, and lock on lid close.
# What was there before is recorded so uninstall.sh can put it back.
set -euo pipefail

name=omarchy-disable-screen-lock-plugin
shell_json="$HOME/.config/omarchy/shell.json"
bindings="$HOME/.config/hypr/bindings.lua"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/$name"
state="$state_dir/state.json"
begin="-- >>> $name >>>"
end="-- <<< $name <<<"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

say() { printf '%s\n' "$*"; }
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

command -v jq >/dev/null || fail "jq is required."
[[ -f $shell_json ]] || fail "$shell_json not found. Is this an Omarchy system?"

unit_exists() { systemctl --user cat "$1" >/dev/null 2>&1; }
unit_state() { systemctl --user is-enabled "$1" 2>/dev/null || true; }

# Remove our block from bindings.lua, with the blank line before it.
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

mkdir -p "$state_dir"

# 1. Record the original settings, once: running install.sh again must not
#    overwrite them with the values it set itself.
if [[ ! -f $state ]]; then
  stamp=$(date +%Y%m%d-%H%M%S)
  cp "$shell_json" "$state_dir/shell.json.$stamp"
  [[ -f $bindings ]] && cp "$bindings" "$state_dir/bindings.lua.$stamp"
  jq -n \
    --argjson screensaver "$(jq '.idle.screensaver // null' "$shell_json")" \
    --argjson lock "$(jq '.idle.lock // null' "$shell_json")" \
    --arg sleepLock "$(unit_state omarchy-sleep-lock.service)" \
    --arg coloredPencils "$(unit_state colored-pencils-screensaver.service)" \
    --arg backup "$stamp" \
    '{screensaver: $screensaver, lock: $lock, sleepLock: $sleepLock,
      coloredPencils: $coloredPencils, backup: $backup}' >"$state"
fi

# 2. Idle: no screensaver, no lock (0 means off).
tmp=$(mktemp "$shell_json.XXXXXX")
jq '.idle.screensaver = 0 | .idle.lock = 0' "$shell_json" >"$tmp" && mv "$tmp" "$shell_json"
say "Idle screensaver and idle lock: off"

# 3. Before sleep: the service that locks the session when the system suspends.
if unit_exists omarchy-sleep-lock.service; then
  systemctl --user mask --now omarchy-sleep-lock.service >/dev/null 2>&1
  say "Lock before sleep: off"
fi

# 4. Lid close: keep the display handling, drop the lock.
if [[ -f $bindings ]]; then
  strip_block
  if command -v omarchy-hyprland-monitor-clamshell >/dev/null; then
    action='o.rebind("switch:on:" .. lid, nil, "omarchy-hyprland-monitor-clamshell", { locked = true })'
  else
    action='hl.unbind("switch:on:" .. lid)'
  fi
  cat >>"$bindings" <<EOF

$begin
-- Closing the lid no longer locks the screen (was: omarchy-system-lid-close).
-- Added by $name; its uninstall.sh removes this block.
for _, lid in ipairs({ "Lid Switch", "Apple SMC power/lid events", "cros_ec_buttons", "gpio-keys" }) do
  $action
end
$end
EOF
  if command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null
    errors=$(hyprctl configerrors 2>/dev/null | grep -v '^\s*$' || true)
    if [[ -n $errors ]]; then
      strip_block
      hyprctl reload >/dev/null
      fail "Hyprland rejected the lid-close override, so it was removed again:
$errors"
    fi
  fi
  say "Lock on lid close: off"
else
  say "Skipped lid close: $bindings not found (this needs Omarchy's Lua Hyprland config)."
fi

# 5. A screensaver installed by the Colored Pencils theme runs on its own timer.
if [[ $(unit_state colored-pencils-screensaver.service) == enabled ]]; then
  systemctl --user disable --now colored-pencils-screensaver.service >/dev/null 2>&1
  say "Colored Pencils screensaver: off"
fi

say ""
say "Done. Manual locking (Super + Ctrl + L) still works."
say "Check: $here/status.sh    Undo: $here/uninstall.sh"
