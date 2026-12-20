# Omarchy Disable Screen Lock Plugin

**English** | [Español](README.es.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

Stops an [Omarchy](https://omarchy.org) machine from starting a screensaver or locking the screen on its own. Long downloads, builds and renders stay in view, and you come back to your desktop instead of a password prompt.

```bash
git clone https://github.com/Freecode100Year/omarchy-Disable-Screen-Lock-Plugin ~/.local/share/omarchy-disable-screen-lock-plugin
~/.local/share/omarchy-disable-screen-lock-plugin/install.sh
```

It takes effect at once; there is no need to log out.

## What it turns off

| Trigger | Omarchy default | After install | How |
|---|---|---|---|
| Screensaver on idle | after 150 s | never | `idle.screensaver = 0` in `~/.config/omarchy/shell.json` |
| Lock on idle | after 300 s | never | `idle.lock = 0` in the same file |
| Lock before sleep | on | off | masks the user service `omarchy-sleep-lock` |
| Lock on lid close | on | off | a marked block in `~/.config/hypr/bindings.lua` keeps the lid's display handling and drops the lock |
| [Colored Pencils](https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme) screensaver | if installed | off | disables its user service |

Nothing under `/usr/share/omarchy` is touched, so `omarchy update` leaves these settings alone.

## Check

```bash
~/.local/share/omarchy-disable-screen-lock-plugin/status.sh
```

```
Screensaver
  Omarchy screensaver on idle  off
  Colored Pencils screensaver  off
Automatic lock
  Lock on idle                 off
  Lock before sleep            off
  Lock on lid close            off
```

## Undo

```bash
~/.local/share/omarchy-disable-screen-lock-plugin/uninstall.sh
```

The installer records each setting before changing it, and the uninstaller puts back exactly those values. Copies of the original files stay in `~/.local/state/omarchy-disable-screen-lock-plugin/`.

## Good to know

- **You can still lock by hand**: `Super + Ctrl + L`, or Lock in the system menu.
- **Sleep still pauses downloads.** Locking does not stop a download, but sleep cuts the network. On battery, closing the lid still puts the laptop to sleep; when plugged in, Omarchy keeps it awake with the lid closed. This plugin does not change either.
- **Anyone at the keyboard can use the machine.** Only use it where that is fine.
- **Requirements**: Omarchy with the Lua Hyprland config (Omarchy 4, Hyprland 0.57 or later) and `jq`. Tested on Omarchy 4.6.1 with Hyprland 0.57.2.
- **Tests**: `tests/run.sh <shell.json> <bindings.lua>` runs install, a second install, and uninstall against copies of those files, in a throwaway home with stubbed `systemctl` and `hyprctl`.
