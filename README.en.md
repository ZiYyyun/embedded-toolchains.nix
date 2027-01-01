[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Français](README.fr.md)

![embedded-toolchains.nix — Nix tools for embedded development](assets/banner.png)

| Vendor / chip | Toolchain / tools | Environment |
| --- | --- | --- |
| ST · STM32 | ARM GCC, OpenOCD, ST-Link, stm32flash | `stm` |
| Espressif · ESP32 / S3 / C3 | ESP-IDF, EIM, Espressif-IDE, esptool, espflash, PlatformIO | `esp` |
| Nordic · nRF family | ARM GCC, OpenOCD, probe-rs | `nordic` |
| Luat (合宙) · Air780EPM / Air32F103 / ESP32-C3 | luatos-cli, luatool, mkscriptbin, ARM / RISC-V GCC | `luatos` |
| Jieli · AC63 / AC69 / AC79 / AC792 / AC82N | Vendor toolchain and SDK setup¹ | `jieli` |
| SEGGER · J-Link | JLinkExe launcher environment¹ | `segger` |
| NXP / generic ARMv7 Linux | ARMv7 GCC, UUU, U-Boot / image tools | `arm32` |
| Generic ARM64 Linux | AArch64 GCC, U-Boot / image tools | `arm64` |
| Allwinner · ARMv7 SoC | ARMv7 GCC, sunxi-tools | `allwinner` |
| Rockchip · RK3568 / RK3588 | AArch64 GCC, rkdeveloptool, rkflashtool | `rockchip` |

Host: `x86_64-linux`. The table lists development tool environments; see the [support matrix](docs/support.md) for board-specific SDK and flashing validation. ¹ Vendor software must be supplied by the user or installed explicitly. The Nordic environment does not include nrfutil / J-Link by default.

```bash
nix develop github:ZiYyyun/embedded-toolchains.nix#stm  # Use an environment name from the table
nix run github:ZiYyyun/embedded-toolchains.nix#luatos-cli -- --help
nix build github:ZiYyyun/embedded-toolchains.nix#luatos-utils
nix run github:ZiYyyun/embedded-toolchains.nix#eim
nix run github:ZiYyyun/embedded-toolchains.nix#espressif-ide
```

Standalone packages: `eim` · `espressif-ide` · `luatool` · `luatos-utils` (mkscriptbin) · `luatos-cli` · `luatools` (Wine) · `riscv64-compat` · `jieli-setup`.

For Jieli, run `jieli-setup` to initialize and `jcd` to switch SDK directories. For SEGGER, set `SEGGER_JLINK_HOME`, then run `jlink-exe`. In an ESP project, run `esp-configure-vscode` to configure the editor.

[Espressif GUIs](docs/esp-gui.md) · Further documentation (Chinese): [implementation plan](plan.md) · [support and validation](docs/support.md) · [3rd-party Flakes indexing](docs/search-index.md) · [provenance](docs/provenance.md) · [license review](docs/licensing.md).
