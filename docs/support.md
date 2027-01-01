# 支持与验证状态

验证主机：x86_64-linux。初次提取日期：2026-12-28。

| 接口 | 内容 | 当前验证 |
| --- | --- | --- |
| eim | 官方 ESP-IDF Installation Manager 0.23.4，GUI / CLI | 本地构建、CLI、pip / venv / SSL / FHS 子进程测试通过；GUI 安装向导系统与 Python 检查通过 |
| espressif-ide | 官方 Eclipse IDE 4.5.0，含 Java 25 | 本地构建、headless 插件清单、GUI 工作区 / ESP-IDF Manager、从 IDE 启动固定版本 EIM 通过 |
| luatool | 固定上游提交的 Python 串口工具 | 已构建，--help 通过 |
| luatos-utils | 目前仅打包 mkscriptbin，不含上游所有脚本 | 已构建，实际生成脚本镜像检查通过；已修复上游路径分配越界 |
| luatos-cli | 固定 Gitee 提交的 Rust CLI | 已由 GitHub Actions 实际构建，--help 检查通过（8dadf01） |
| luatools | Wine GUI，独立可写前缀 | 已提取，GUI/下载源/运行未验证 |
| riscv64-compat | 指定 GCC 和 binutils 的前缀别名 | 构建与 gcc --version 检查通过 |
| jieli-setup | 显式下载/SDK 克隆命令 | 包构建与 Bash 语法通过；未运行安装 |
| stm | ARM GCC、ST-Link、OpenOCD 等 | 最小 ARM 目标文件编译通过，未连接硬件 |
| luatos | 三类交叉工具链及自定义工具 | RISC-V 最小编译与别名检查通过，具体芯片 SDK 未验证 |
| esp | ESP-IDF 与独立旧版依赖 | 已通过禁用 IFD 的求值检查；固件构建/烧录待验证 |
| nordic | 通用 GCC、OpenOCD、probe-rs 等 | 不含 nrfutil/J-Link，不声明完整 nRF SDK 支持 |
| segger | steam-run-free 环境中的外部 J-Link launcher | 安装物需用户提供，设备未验证 |
| jieli | 通用构建依赖与显式初始化命令 | 厂商工具链下载、SDK 编译、烧录待验证 |
| arm32 / arm64 | Linux 交叉 GCC、镜像工具 | 实际 Linux 示例编译待验证 |
| allwinner / rockchip | Linux 交叉工具与厂商烧录工具 | 板级编译/烧录待验证 |

裸机最小编译通过仅表示所选编译器能生成对应架构对象，不证明适用于某一具体 MCU。沿用源配置的芯片映射仍需逐项核对，尤其是 LuatOS 的 AIR101/AIR103 与厂商 SDK 工具链要求。

## 当前限制

- NixOS Search **3rd-party Flakes** 的索引检查与收录流程见 [收录说明](search-index.md)。
- 尚未接入公共二进制缓存、定期自动更新和项目模板。
- 原 NixOS 仓库尚未切换为消费本项目。
- 未执行 USB/串口/调试探针/硬件烧录测试。
- 乐鑫 GUI 的用法、维护期限与验证边界见 [图形工具说明](esp-gui.md)；未完成 EIM SDK 下载或固件构建验证。
- public flake 对 LuaTools、rkboot、rkbin 以及尚未获开源授权的自有辅助脚本放行 unfree 求值；再分发仍遵守上游许可。Nordic 厂商工具需用户自行配置许可。
- Wine GUI 以及厂商安装脚本会操作用户目录，只有显式执行才运行。

## 本地验证

```bash
nix flake check --no-build --option allow-import-from-derivation false
nix build .#luatool .#luatos-utils .#jieli-setup .#riscv64-compat --no-link
nix build .#checks.x86_64-linux.cross-compilers .#checks.x86_64-linux.compiler-alias --no-link
```

## 首批验证结果

全量 flake 输出已通过禁止 IFD 的求值检查；格式、Bash 语法、ESP 编辑器设置保留/备份保护验证通过。首次远端 CI（提交 721270e）已通过；后续新增了工具运行及脚本镜像回归检查，其本地检查已通过。

Rust CLI 由 CI 的 luatos-cli-help 检查实际构建并启动验证。官方 flake-info 在独立 CI job 中针对本次公开 GitHub 提交运行，JSON 输出保存为工作流 artifact；[最新 CI 与构建记录](https://github.com/ZiYyyun/embedded-toolchains.nix/actions/workflows/check.yml)。

本地网络的 Rust 依赖获取较慢，因此 Rust CLI 的完整构建证据以 CI 记录为准。
