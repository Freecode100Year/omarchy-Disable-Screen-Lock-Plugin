# Omarchy Disable Screen Lock Plugin

[English](README.md) | [Español](README.es.md) | **简体中文** | [日本語](README.ja.md)

让 [Omarchy](https://omarchy.org) 电脑不再自动启动屏保、不再自动锁屏。长时间的下载、编译、渲染一直显示在屏幕上，回到电脑前看到的是桌面，而不是密码框。

```bash
git clone https://github.com/Freecode100Year/omarchy-Disable-Screen-Lock-Plugin ~/.local/share/omarchy-disable-screen-lock-plugin
~/.local/share/omarchy-disable-screen-lock-plugin/install.sh
```

装完立即生效，不用重新登录。

## 关闭了哪些

| 触发方式 | Omarchy 默认 | 安装后 | 做法 |
|---|---|---|---|
| 空闲启动屏保 | 150 秒后 | 从不 | `~/.config/omarchy/shell.json` 里 `idle.screensaver = 0` |
| 空闲锁屏 | 300 秒后 | 从不 | 同一文件里 `idle.lock = 0` |
| 休眠前锁屏 | 开 | 关 | 屏蔽用户服务 `omarchy-sleep-lock` |
| 合盖锁屏 | 开 | 关 | 在 `~/.config/hypr/bindings.lua` 末尾加一段带标记的配置：合盖仍会切换显示器，但不再锁屏 |
| [Colored Pencils](https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme) 屏保 | 装了才有 | 关 | 停用它的用户服务 |

不改动 `/usr/share/omarchy` 下的任何文件，`omarchy update` 不会把这些设置改回去。

## 查看状态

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

## 恢复

```bash
~/.local/share/omarchy-disable-screen-lock-plugin/uninstall.sh
```

安装时会先记下每项原来的设置，卸载时原样恢复。原始文件的备份留在 `~/.local/state/omarchy-disable-screen-lock-plugin/`。

## 注意事项

- **仍可手动锁屏**：按 `Super + Ctrl + L`，或在系统菜单里选"锁屏"。
- **休眠仍会中断下载。** 锁屏不会让下载停止，但休眠会断网。用电池时合上盖子，笔记本仍会休眠；插着电源合盖，Omarchy 会让它保持运行。这两点本项目都不改。
- **任何人走到电脑前都能直接使用。** 请只在这样没问题的地方使用。
- **运行要求**：使用 Lua 版 Hyprland 配置的 Omarchy（Omarchy 4、Hyprland 0.57 及以上），以及 `jq`。已在 Omarchy 4.6.1、Hyprland 0.57.2 上测试。
- **测试**：`tests/run.sh <shell.json> <bindings.lua>` 在一个临时主目录里，用替身 `systemctl` 和 `hyprctl`，对这两个文件的副本依次跑安装、重复安装和卸载。
