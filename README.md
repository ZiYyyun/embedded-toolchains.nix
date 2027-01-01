[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Français](README.fr.md)

![embedded-toolchains.nix — Nix tools for embedded development](assets/banner.png)

| 厂商 / 主控 | 工具链 / 工具 | 环境 |
| --- | --- | --- |
| ST · STM32 | ARM GCC、OpenOCD、ST-Link、stm32flash | `stm` |
| Espressif · ESP32 / S3 / C3 | ESP-IDF、EIM、Espressif-IDE、esptool、espflash、PlatformIO | `esp` |
| Nordic · nRF 系列 | ARM GCC、OpenOCD、probe-rs | `nordic` |
| 合宙 · Air780EPM / Air32F103 / ESP32-C3 | luatos-cli、luatool、mkscriptbin、ARM / RISC-V GCC | `luatos` |
| 杰理 · AC63 / AC69 / AC79 / AC792 / AC82N | 厂商工具链与 SDK 初始化¹ | `jieli` |
| SEGGER · J-Link | JLinkExe 启动环境¹ | `segger` |
| NXP / 通用 ARMv7 Linux | ARMv7 GCC、UUU、U-Boot / 镜像工具 | `arm32` |
| 通用 ARM64 Linux | AArch64 GCC、U-Boot / 镜像工具 | `arm64` |
| 全志 · ARMv7 SoC | ARMv7 GCC、sunxi-tools | `allwinner` |
| 瑞芯微 · RK3568 / RK3588 | AArch64 GCC、rkdeveloptool、rkflashtool | `rockchip` |

主机：`x86_64-linux`。表格列出开发工具环境，板级 SDK / 烧录验证见 [支持矩阵](docs/support.md)。¹ 厂商安装物需用户提供或显式安装；Nordic 默认不含 nrfutil / J-Link。

```bash
nix develop github:ZiYyyun/embedded-toolchains.nix#stm  # 换成表中的环境名
nix run github:ZiYyyun/embedded-toolchains.nix#luatos-cli -- --help
nix build github:ZiYyyun/embedded-toolchains.nix#luatos-utils
nix run github:ZiYyyun/embedded-toolchains.nix#eim
nix run github:ZiYyyun/embedded-toolchains.nix#espressif-ide
```

独立包：`eim` · `espressif-ide` · `luatool` · `luatos-utils`（mkscriptbin）· `luatos-cli` · `luatools`（Wine）· `riscv64-compat` · `jieli-setup`。

杰理运行 `jieli-setup` 初始化、`jcd` 切换 SDK；SEGGER 设置 `SEGGER_JLINK_HOME` 后运行 `jlink-exe`；ESP 项目运行 `esp-configure-vscode` 配置编辑器。

[乐鑫 GUI](docs/esp-gui.md) · [实施计划](plan.md) · [支持与验证](docs/support.md) · [3rd-party Flakes 收录](docs/search-index.md) · [来源](docs/provenance.md) · [许可核查](docs/licensing.md)
