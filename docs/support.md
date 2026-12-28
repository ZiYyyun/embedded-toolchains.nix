# 支持与验证状态

验证主机：x86_64-linux。初次提取日期：2026-12-28。

| 接口 | 内容 | 当前验证 |
| --- | --- | --- |
| luatool | 固定上游提交的 Python 串口工具 | 已构建，--help 通过 |
| luatos-utils | 目前仅打包 mkscriptbin，不含上游所有脚本 | 已构建，无参数用法输出通过 |
| luatos-cli | 固定 Gitee 提交的 Rust CLI | 求值通过，实际构建待完成 |
| luatools | Wine GUI，独立可写前缀 | 已提取，GUI/下载源/运行未验证 |
| riscv64-compat | 指定 GCC 和 binutils 的前缀别名 | 构建与 gcc --version 检查通过 |
| jieli-setup | 显式下载/SDK 克隆命令 | 包构建与 Bash 语法通过；未运行安装 |
| stm | ARM GCC、ST-Link、OpenOCD 等 | 最小 ARM 目标文件编译通过，未连接硬件 |
| luatos | 三类交叉工具链及自定义工具 | RISC-V 最小编译与别名检查通过，具体芯片 SDK 未验证 |
| esp | ESP-IDF 与独立旧版依赖 | 禁用 IFD 的求值检查；固件构建/烧录待验证 |
| nordic | 通用 GCC、OpenOCD、probe-rs 等 | 不含 nrfutil/J-Link，不声明完整 nRF SDK 支持 |
| segger | steam-run-free 环境中的外部 J-Link launcher | 安装物需用户提供，设备未验证 |
| jieli | 通用构建依赖与显式初始化命令 | 厂商工具链下载、SDK 编译、烧录待验证 |
| arm32 / arm64 | Linux 交叉 GCC、镜像工具 | 实际 Linux 示例编译待验证 |
| allwinner / rockchip | Linux 交叉工具与厂商烧录工具 | 板级编译/烧录待验证 |

裸机最小编译通过仅表示所选编译器能生成对应架构对象，不证明适用于某一具体 MCU。沿用源配置的芯片映射仍需逐项核对，尤其是 LuatOS 的 AIR101/AIR103 与厂商 SDK 工具链要求。

## 当前限制

- 尚未申请 NixOS Search **3rd-party Flakes** 收录。
- 尚未接入公共二进制缓存、定期自动更新和项目模板。
- 原 NixOS 仓库尚未切换为消费本项目。
- 未执行 USB/串口/调试探针/硬件烧录测试。
- public flake 仅对 LuaTools、rkboot 和 rkbin 放行 unfree 求值；再分发仍遵守上游许可。Nordic 厂商工具需用户自行配置许可。
- Wine GUI 以及厂商安装脚本会操作用户目录，只有显式执行才运行。

## 本地验证

```bash
nix flake check --no-build --option allow-import-from-derivation false
nix build .#luatool .#luatos-utils .#jieli-setup .#riscv64-compat --no-link
nix build .#checks.x86_64-linux.cross-compilers .#checks.x86_64-linux.compiler-alias --no-link
```
