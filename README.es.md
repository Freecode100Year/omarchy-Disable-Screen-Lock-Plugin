# Omarchy Disable Screen Lock Plugin

[English](README.md) | **Español** | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

Impide que un equipo con [Omarchy](https://omarchy.org) inicie el salvapantallas o bloquee la pantalla por su cuenta. Las descargas, compilaciones y renderizados largos siguen a la vista, y al volver encuentras tu escritorio en lugar de una petición de contraseña.

```bash
git clone https://github.com/Freecode100Year/omarchy-Disable-Screen-Lock-Plugin ~/.local/share/omarchy-disable-screen-lock-plugin
~/.local/share/omarchy-disable-screen-lock-plugin/install.sh
```

Surte efecto al momento; no hace falta cerrar sesión.

## Qué desactiva

| Disparador | Por defecto en Omarchy | Tras instalar | Cómo |
|---|---|---|---|
| Salvapantallas por inactividad | a los 150 s | nunca | `idle.screensaver = 0` en `~/.config/omarchy/shell.json` |
| Bloqueo por inactividad | a los 300 s | nunca | `idle.lock = 0` en el mismo archivo |
| Bloqueo antes de suspender | activado | desactivado | enmascara el servicio de usuario `omarchy-sleep-lock` |
| Bloqueo al cerrar la tapa | activado | desactivado | un bloque marcado en `~/.config/hypr/bindings.lua` mantiene el manejo de pantallas de la tapa y quita el bloqueo |
| Salvapantallas de [Colored Pencils](https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme) | si está instalado | desactivado | deshabilita su servicio de usuario |

No toca nada en `/usr/share/omarchy`, así que `omarchy update` respeta estos ajustes.

## Comprobar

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

## Deshacer

```bash
~/.local/share/omarchy-disable-screen-lock-plugin/uninstall.sh
```

El instalador anota cada ajuste antes de cambiarlo y el desinstalador restaura exactamente esos valores. Las copias de los archivos originales quedan en `~/.local/state/omarchy-disable-screen-lock-plugin/`.

## Conviene saber

- **Puedes bloquear a mano**: `Super + Ctrl + L`, o Bloquear en el menú del sistema.
- **La suspensión sigue pausando las descargas.** Bloquear no detiene una descarga, pero suspender corta la red. Con batería, cerrar la tapa sigue suspendiendo el portátil; enchufado, Omarchy lo mantiene despierto con la tapa cerrada. Este plugin no cambia ninguna de las dos cosas.
- **Cualquiera frente al teclado puede usar el equipo.** Úsalo solo donde eso no sea un problema.
- **Requisitos**: Omarchy con la configuración de Hyprland en Lua (Omarchy 4, Hyprland 0.57 o posterior) y `jq`. Probado en Omarchy 4.6.1 con Hyprland 0.57.2.
- **Pruebas**: `tests/run.sh <shell.json> <bindings.lua>` ejecuta la instalación, una segunda instalación y la desinstalación sobre copias de esos archivos, en un directorio personal temporal con `systemctl` y `hyprctl` simulados.
