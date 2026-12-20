# Omarchy Disable Screen Lock Plugin

[English](README.md) | [Español](README.es.md) | [简体中文](README.zh-CN.md) | **日本語**

[Omarchy](https://omarchy.org) のマシンが勝手にスクリーンセーバーを起動したり、画面をロックしたりしないようにします。時間のかかるダウンロードやビルド、レンダリングは画面に表示されたままで、戻ってきたときにはパスワード入力ではなくデスクトップが表示されています。

```bash
git clone https://github.com/Freecode100Year/omarchy-Disable-Screen-Lock-Plugin ~/.local/share/omarchy-disable-screen-lock-plugin
~/.local/share/omarchy-disable-screen-lock-plugin/install.sh
```

すぐに反映され、ログアウトは不要です。

## 無効にするもの

| きっかけ | Omarchy の既定 | インストール後 | 方法 |
|---|---|---|---|
| アイドル時のスクリーンセーバー | 150 秒後 | 起動しない | `~/.config/omarchy/shell.json` の `idle.screensaver = 0` |
| アイドル時のロック | 300 秒後 | ロックしない | 同じファイルの `idle.lock = 0` |
| スリープ前のロック | オン | オフ | ユーザーサービス `omarchy-sleep-lock` をマスク |
| 蓋を閉じたときのロック | オン | オフ | `~/.config/hypr/bindings.lua` に目印付きのブロックを追加し、蓋のディスプレイ切り替えは残してロックだけを外す |
| [Colored Pencils](https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme) のスクリーンセーバー | 入れている場合 | オフ | そのユーザーサービスを無効化 |

`/usr/share/omarchy` 以下には一切手を加えないので、`omarchy update` でこの設定が戻ることはありません。

## 状態の確認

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

## 元に戻す

```bash
~/.local/share/omarchy-disable-screen-lock-plugin/uninstall.sh
```

インストール時に変更前の設定を記録し、アンインストール時にその値をそのまま戻します。元のファイルのコピーは `~/.local/state/omarchy-disable-screen-lock-plugin/` に残ります。

## 知っておきたいこと

- **手動ではロックできます**：`Super + Ctrl + L`、またはシステムメニューの「ロック」。
- **スリープではダウンロードが止まります。** ロックしてもダウンロードは止まりませんが、スリープするとネットワークが切れます。バッテリー駆動中に蓋を閉じるとスリープし、電源につないでいるときは蓋を閉じても Omarchy が動かし続けます。どちらもこのプラグインでは変えていません。
- **キーボードの前にいる人なら誰でも使えてしまいます。** それで問題のない場所でだけ使ってください。
- **動作条件**：Lua 版 Hyprland 設定の Omarchy（Omarchy 4、Hyprland 0.57 以降）と `jq`。Omarchy 4.6.1 と Hyprland 0.57.2 で確認済みです。
- **テスト**：`tests/run.sh <shell.json> <bindings.lua>` は、使い捨てのホームディレクトリと `systemctl`・`hyprctl` の代役を使い、2 つのファイルのコピーに対してインストール、2 回目のインストール、アンインストールを順に実行します。
