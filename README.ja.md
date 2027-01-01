[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Français](README.fr.md)

![embedded-toolchains.nix — 組み込み開発向け Nix ツール](assets/banner.png)

| メーカー / チップ | ツールチェーン / ツール | 環境 |
| --- | --- | --- |
| ST · STM32 | ARM GCC、OpenOCD、ST-Link、stm32flash | `stm` |
| Espressif · ESP32 / S3 / C3 | ESP-IDF、EIM、Espressif-IDE、esptool、espflash、PlatformIO | `esp` |
| Nordic · nRF シリーズ | ARM GCC、OpenOCD、probe-rs | `nordic` |
| Luat（合宙）· Air780EPM / Air32F103 / ESP32-C3 | luatos-cli、luatool、mkscriptbin、ARM / RISC-V GCC | `luatos` |
| Jieli（杰理）· AC63 / AC69 / AC79 / AC792 / AC82N | メーカー製ツールチェーンと SDK のセットアップ¹ | `jieli` |
| SEGGER · J-Link | JLinkExe の起動環境¹ | `segger` |
| NXP / 汎用 ARMv7 Linux | ARMv7 GCC、UUU、U-Boot / イメージ作成ツール | `arm32` |
| 汎用 ARM64 Linux | AArch64 GCC、U-Boot / イメージ作成ツール | `arm64` |
| Allwinner（全志）· ARMv7 SoC | ARMv7 GCC、sunxi-tools | `allwinner` |
| Rockchip（瑞芯微）· RK3568 / RK3588 | AArch64 GCC、rkdeveloptool、rkflashtool | `rockchip` |

ホスト：`x86_64-linux`。表は開発ツール環境の一覧です。ボード固有の SDK や書き込みの検証状況は[対応状況](docs/support.md)を参照してください。¹ メーカー製ソフトウェアは、ユーザーが用意するか、明示的にインストールする必要があります。Nordic 環境には、デフォルトでは nrfutil / J-Link は含まれません。

```bash
nix develop github:ZiYyyun/embedded-toolchains.nix#stm  # 表にある環境名に置き換えてください
nix run github:ZiYyyun/embedded-toolchains.nix#luatos-cli -- --help
nix build github:ZiYyyun/embedded-toolchains.nix#luatos-utils
nix run github:ZiYyyun/embedded-toolchains.nix#eim
nix run github:ZiYyyun/embedded-toolchains.nix#espressif-ide
```

個別パッケージ：`eim` · `espressif-ide` · `luatool` · `luatos-utils`（mkscriptbin）· `luatos-cli` · `luatools`（Wine）· `riscv64-compat` · `jieli-setup`。

Jieli は `jieli-setup` で初期設定し、`jcd` で SDK ディレクトリを切り替えます。SEGGER は `SEGGER_JLINK_HOME` を設定してから `jlink-exe` を実行します。ESP プロジェクトでは `esp-configure-vscode` でエディターを設定できます。

[Espressif GUI](docs/esp-gui.md) · 詳細ドキュメント（中国語）：[実装計画](plan.md) · [対応状況と検証](docs/support.md) · [3rd-party Flakes への登録](docs/search-index.md) · [出典](docs/provenance.md) · [ライセンス調査](docs/licensing.md)。
