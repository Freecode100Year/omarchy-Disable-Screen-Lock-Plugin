#!/bin/bash
# Show whether anything can still start the screensaver or lock the screen.
set -uo pipefail

name=omarchy-disable-screen-lock-plugin
shell_json="$HOME/.config/omarchy/shell.json"
bindings="$HOME/.config/hypr/bindings.lua"

row() { printf '  %-28s %s\n' "$1" "$2"; }
onoff() { [[ $1 == 0 ]] && echo "off" || echo "on (${1}s)"; }

screensaver=$(jq -r '.idle.screensaver // "default"' "$shell_json" 2>/dev/null)
lock=$(jq -r '.idle.lock // "default"' "$shell_json" 2>/dev/null)
[[ $screensaver == default ]] && screensaver=$(jq -r '.idle.screensaver' "${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy/shell.json" 2>/dev/null)
[[ $lock == default ]] && lock=$(jq -r '.idle.lock' "${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy/shell.json" 2>/dev/null)

sleep_lock=$(systemctl --user is-enabled omarchy-sleep-lock.service 2>/dev/null)
[[ -z $sleep_lock ]] && sleep_lock="not installed"
cp_saver=$(systemctl --user is-active colored-pencils-screensaver.service 2>/dev/null || true)

echo "Screensaver"
row "Omarchy screensaver on idle" "$(onoff "$screensaver")"
[[ $cp_saver == active ]] && row "Colored Pencils screensaver" "on" || row "Colored Pencils screensaver" "off"
echo "Automatic lock"
row "Lock on idle" "$(onoff "$lock")"
[[ $sleep_lock == masked ]] && row "Lock before sleep" "off" || row "Lock before sleep" "on ($sleep_lock)"
if [[ -f $bindings ]] && grep -qxF -- "-- >>> $name >>>" "$bindings"; then
  row "Lock on lid close" "off"
else
  row "Lock on lid close" "on"
fi

if command -v omarchy-shell >/dev/null; then
  timers=$(omarchy-shell idle status 2>/dev/null | jq -r '[.timers.screensaver, .timers.lock] | map(tostring) | join("/")' 2>/dev/null)
  [[ -n $timers ]] && row "Shell idle timers running" "screensaver/lock: $timers"
fi
