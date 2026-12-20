#!/bin/bash
# Run install/uninstall/status against a throwaway HOME with stubbed
# systemctl, hyprctl and omarchy-shell, so the real session is never touched.
#   tests/run.sh <shell.json> <bindings.lua>
set -uo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox=$(mktemp -d); trap 'rm -rf "$sandbox"' EXIT
export HOME="$sandbox/home" XDG_STATE_HOME="$sandbox/home/.local/state" HYPRLAND_INSTANCE_SIGNATURE=test
mkdir -p "$HOME/.config/omarchy" "$HOME/.config/hypr" "$sandbox/bin" "$sandbox/units"
cp "$1" "$HOME/.config/omarchy/shell.json"; cp "$2" "$HOME/.config/hypr/bindings.lua"
cp "$1" "$sandbox/orig-shell.json"; cp "$2" "$sandbox/orig-bindings.lua"
echo enabled >"$sandbox/units/omarchy-sleep-lock.service"
echo enabled >"$sandbox/units/colored-pencils-screensaver.service"

cat >"$sandbox/bin/systemctl" <<STUB
#!/bin/bash
u="$sandbox/units"; [[ \$1 == --user ]] && shift; cmd=\$1; shift
[[ \${1:-} == --now ]] && shift; unit=\${1:-}
case \$cmd in
  cat) [[ -f \$u/\$unit ]] ;;
  is-enabled) s=\$(cat "\$u/\$unit" 2>/dev/null) || exit 1; echo "\$s"; [[ \$s == enabled ]] ;;
  is-active) [[ \$(cat "\$u/\$unit" 2>/dev/null) == enabled ]] && echo active || { echo inactive; exit 3; } ;;
  mask) echo masked >"\$u/\$unit"; mkdir -p "$HOME/.config/systemd/user"; ln -sf /dev/null "$HOME/.config/systemd/user/\$unit" ;;
  unmask) echo enabled >"\$u/\$unit"; rm -f "$HOME/.config/systemd/user/\$unit" ;;
  enable) echo enabled >"\$u/\$unit" ;;
  disable) echo disabled >"\$u/\$unit" ;;
  start|stop|daemon-reload) ;;
esac
STUB
cat >"$sandbox/bin/hyprctl" <<STUB
#!/bin/bash
[[ \$1 == configerrors ]] && { luac -p "$HOME/.config/hypr/bindings.lua" 2>&1 || true; }
exit 0
STUB
cat >"$sandbox/bin/omarchy-shell" <<'STUB'
#!/bin/bash
echo '{"timers":{"screensaver":false,"lock":false}}'
STUB
chmod +x "$sandbox/bin/"*
export PATH="$sandbox/bin:$PATH"

pass=0; failn=0
check() { if eval "$2"; then echo "  ✓ $1"; pass=$((pass+1)); else echo "  ✗ $1"; failn=$((failn+1)); fi; }
markers() { grep -c -- '-- >>> omarchy-disable-screen-lock-plugin >>>' "$HOME/.config/hypr/bindings.lua"; }

echo "== install"
"$repo/install.sh" >/dev/null || echo "  install.sh exited $?"
check "idle screensaver 0" '[[ $(jq .idle.screensaver $HOME/.config/omarchy/shell.json) == 0 ]]'
check "idle lock 0" '[[ $(jq .idle.lock $HOME/.config/omarchy/shell.json) == 0 ]]'
check "sleep lock masked" '[[ $(cat $sandbox/units/omarchy-sleep-lock.service) == masked ]]'
check "Colored Pencils screensaver disabled" '[[ $(cat $sandbox/units/colored-pencils-screensaver.service) == disabled ]]'
check "one lid block" '[[ $(markers) == 1 ]]'
check "bindings.lua is valid Lua" 'luac -p $HOME/.config/hypr/bindings.lua'
cp "$XDG_STATE_HOME/omarchy-disable-screen-lock-plugin/state.json" "$sandbox/state1.json"
"$repo/status.sh" | sed 's/^/    /'

echo "== install again"
"$repo/install.sh" >/dev/null
check "still one lid block" '[[ $(markers) == 1 ]]'
check "original record kept" 'cmp -s $sandbox/state1.json $XDG_STATE_HOME/omarchy-disable-screen-lock-plugin/state.json'

echo "== uninstall"
"$repo/uninstall.sh" >/dev/null || echo "  uninstall.sh exited $?"
check "shell.json back to original" 'diff <(jq -S . $sandbox/orig-shell.json) <(jq -S . $HOME/.config/omarchy/shell.json) >/dev/null'
check "bindings.lua byte-identical" 'cmp -s $sandbox/orig-bindings.lua $HOME/.config/hypr/bindings.lua'
check "sleep lock enabled" '[[ $(cat $sandbox/units/omarchy-sleep-lock.service) == enabled ]]'
check "Colored Pencils screensaver enabled" '[[ $(cat $sandbox/units/colored-pencils-screensaver.service) == enabled ]]'
check "record removed" '[[ ! -f $XDG_STATE_HOME/omarchy-disable-screen-lock-plugin/state.json ]]'
"$repo/status.sh" | sed 's/^/    /'

echo "== uninstall without a record (shell.json had no idle keys)"
jq 'del(.idle)' "$sandbox/orig-shell.json" >"$HOME/.config/omarchy/shell.json"
"$repo/install.sh" >/dev/null; rm -f "$XDG_STATE_HOME/omarchy-disable-screen-lock-plugin/state.json"
"$repo/uninstall.sh" >/dev/null
check "idle keys removed, Omarchy defaults apply" '[[ $(jq ".idle" $HOME/.config/omarchy/shell.json) == null ]]'
check "lid block removed" '[[ $(markers) == 0 ]]'

echo; echo "$pass passed, $failn failed"; [[ $failn == 0 ]]
