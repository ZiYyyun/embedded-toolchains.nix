# embedded-toolchains.nix

面向嵌入式开发的 Nix 软件包、开发环境和厂商 SDK 适配集合，初次提取自 [ZiYyun-NixOSConfiguration](https://github.com/ZiYyyun/ZiYyun-NixOSConfiguration)。

首版施工中，主机平台为 `x86_64-linux`。计划覆盖 STM32、ESP32、Nordic、SEGGER、LuatOS、杰理、ARM32/ARM64 Linux、全志和瑞芯微。

```bash
nix develop github:ZiYyyun/embedded-toolchains.nix#stm
nix develop github:ZiYyyun/embedded-toolchains.nix#luatos
nix run github:ZiYyyun/embedded-toolchains.nix#luatool -- --help
nix build github:ZiYyyun/embedded-toolchains.nix#luatos-utils
```

独立包：`luatool`、`luatos-utils`（目前提供 `mkscriptbin`）、`luatos-cli`、`luatools`（Wine GUI）、`riscv64-compat`、`jieli-setup`。

开发环境：`stm`、`esp`、`nordic`、`segger`、`luatos`、`jieli`、`arm32`、`arm64`、`allwinner`、`rockchip`。环境有求值和构建成本，实际验证层次见 [支持矩阵](docs/support.md)。

杰理进入 shell 后显式执行 `jieli-setup` 安装工具链与选择 SDK，使用 `jcd` 切换目录。SEGGER 需用户安装 J-Link 后设置 `SEGGER_JLINK_HOME`，以 `jlink-exe` 启动。ESP 项目可显式执行 `esp-configure-vscode` 配置编辑器；已有配置会备份，已有备份时停止。

Nordic 默认环境提供 GCC、OpenOCD、probe-rs 等通用工具；`nrfutil`/J-Link 需要用户另行配置厂商许可，默认不自动接受。公共包集仅对 LuaTools、rkboot、rkbin 放行 unfree 求值；这不授予上游软件的再分发许可。overlay 消费者需在自己的 nixpkgs 配置中放行所需 unfree 包。

ESP 使用单独锁定的 nixpkgs 与上游 overlay，并保留特定 ecdsa 兼容例外。通用环境不再引入 EOL .NET 6。SDK 与交叉编译目标是否匹配须按具体芯片确认。

目标搜索入口为 NixOS Search **3rd-party Flakes**，通过 [`flakes/manual.toml`](https://github.com/NixOS/nixos-search/blob/main/flakes/manual.toml) 申请收录；当前尚未提交申请。详细实施步骤见 [plan.md](plan.md)，来源与许可状态见 [provenance](docs/provenance.md)。
