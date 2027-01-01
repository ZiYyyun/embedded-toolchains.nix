# embedded-toolchains.nix 实施计划

规划日期：2026-12-28。状态：规划完成，待迁移实现。

## 目标与首版边界

建立独立的公共 Nix flake 仓库，承载已有嵌入式软件包、十个平台开发环境、厂商工具适配、验证和自动更新。参考 numtide/llm-agents.nix 的包发布、overlay、更新和缓存机制，根据嵌入式 SDK 兼容要求实施。

原 NixOS 配置仓库通过 flake input 消费本项目，继续提供原有 devShell 名称。新仓库不得依赖个人主机配置、用户名、Home Manager 或源仓库的相对路径。

首版完整验证平台为 x86_64-linux；aarch64-linux 按包逐项验证后开放。编译目标架构与运行工具的主机架构分别记录。macOS、全量厂商 IDE、板级 BSP 与完整 SDK 版本矩阵暂不列入首版。

## 已核对的现有资产

来源仓库：https://github.com/ZiYyyun/ZiYyun-NixOSConfiguration

清单基于规划当日实际工作区，包含尚未提交的修改。迁移时重新核对工作区差异并记录来源提交及实际内容，避免只复制远端旧版本；保留原文件的版权与许可信息。

| 资产 | 原仓库路径 | 首版处理 |
| --- | --- | --- |
| STM32 环境 | dev_toolchains/embedded/stm.nix | 保留 stm：ARM embedded GCC、OpenOCD、ST-Link、stm32flash |
| ESP32 环境 | dev_toolchains/embedded/esp.nix | 保留 esp：ESP-IDF、烧录/串口/调试工具，隔离旧版依赖 |
| Nordic 环境 | dev_toolchains/embedded/nordic.nix | 保留 nordic；说明现有工具组合不等于完整 nRF SDK |
| SEGGER 环境 | dev_toolchains/embedded/segger.nix | 保留 segger 与 jlink-exe wrapper，实际安装物由用户提供 |
| LuatOS 环境 | dev_toolchains/embedded/luatos.nix | 保留 luatos 与 RISC-V/ARM 工具链兼容逻辑 |
| 杰理环境 | dev_toolchains/embedded/jieli.nix | 保留 jieli，覆盖现有 AC63/AC69/AC79/AC792/AC82N 工作流 |
| 通用 Linux 交叉环境 | dev_toolchains/embedded/arm32.nix、arm64.nix | 保留 arm32、arm64；arm32 含 NXP UUU |
| 全志环境 | dev_toolchains/embedded/allwinner.nix | 保留 allwinner：ARMv7、sunxi-tools、镜像工具 |
| 瑞芯微环境 | dev_toolchains/embedded/rockchip.nix | 保留 rockchip：ARM64、rkdeveloptool/rkflashtool/rkbin/rkboot |
| 共享包组 | dev_toolchains/libs/embedded-packages.nix | 整理到 lib，继续复用 nixpkgs 已有软件包 |
| shell 构造器 | dev_toolchains/libs/embedded-mcu-shell.nix、embedded-linux-cross-shell.nix、shell-banner.nix | 提取为独立仓库内 helper |
| LuatOS 原生包 | packages/custom/source/luatos-tools/default.nix | 拆成 luatool、luatos-utils、luatos-cli 三个独立 package |
| LuaTools GUI | packages/custom/winapps/luatools.nix、wine-app.nix | 迁移所需 Wine helper；作为可选 GUI 包 |
| 杰理初始化与 hook | shells/jieli-setup.sh、jieli-hook.sh | 参数化目录，安装改为显式执行 |
| LuatOS 编译器别名 | shells/luatos-hook.sh | 从选定编译器生成别名包 |
| 平台文档 | wiki/Dev-Embedded-Toolchains.md | 提取通用使用说明，个人约定留在原仓库 |
| 输入与输出装配 | flake.nix | 提取 ESP 独立输入和十个 shell 的装配关系 |

现有资产包含自定义包、上游软件组合与外部安装适配。README 和支持矩阵明确说明各工具来源及验证状态。

## 对外接口

- packages.<system>：独立发布 luatool、luatos-utils、luatos-cli、可选 luatools、jlink-exe 及可打包的辅助工具。每项必须为 derivation；不将嵌套 attrset 直接作为 package 输出。
- devShells.<system>：stm、esp、nordic、segger、luatos、jieli、arm32、arm64、allwinner、rockchip。
- apps.<system>：提供显式初始化或编辑器配置入口，名称在实现时随对应命令确定。
- overlays.default：以 pkgs.embeddedTools 命名空间暴露本仓库包，减少覆盖上游属性的风险。
- checks.<system>：包启动、最小编译、shell 环境与元数据验证。
- templates：后续增加 STM32、ESP-IDF、LuatOS 的最小项目模板。

示例是目标接口，完成对应阶段后才可用：

```bash
nix develop github:ZiYyyun/embedded-toolchains.nix#stm
nix develop github:ZiYyyun/embedded-toolchains.nix#esp
nix run github:ZiYyyun/embedded-toolchains.nix#luatos-cli -- --help
nix build github:ZiYyyun/embedded-toolchains.nix#luatool
```

## 目录规划

```text
flake.nix
flake.lock
packages/<name>/package.nix
devshells/<platform>.nix
lib/
overlays/
scripts/
checks/
templates/
docs/
.github/workflows/
```

初期采用明确的包注册，包规模扩大后再引入自动发现。避免直接复制参考仓库中与本项目无关的构建框架和依赖。

## 发布前整理项

1. luatool 与 luatos-utils 目前引用 master/main，版本为 unstable-2023。固定到实际提交，核对 hash、许可证、版本日期、homepage、description、platforms 和 mainProgram。
2. luatos-cli 保留固定提交、Cargo hash、libudev 依赖和移除上游 Cargo 镜像配置的兼容处理；重新验证后再改变补丁。
3. luatos-hook.sh 当前扫描整个 /nix/store。改为仅从所选工具链生成 riscv64-unknown-elf-* 别名，避免使用历史版本；在 store 中生成，不修改用户家目录。
4. 杰理进入 shell 时可能自动下载和交互克隆。改成显式 jieli-setup；统一 JL_HOME、SDK_DIR 等路径。SDK 放在用户可写目录，shell 可用于非交互 CI。
5. 杰理工具链先核对实际文件、宿主依赖、来源、版本及许可。具备稳定可获取来源时再转成固定 hash 的 derivation；受限安装物采用用户提供路径或本地文件的流程。
6. ESP 当前依赖单独锁定的 nixpkgs 25.11 与 nixpkgs-esp-dev，包含特定兼容例外。迁移先复现已有组合，再单独检查新版适配；不得直接 follows 主 nixpkgs 导致兼容性丢失。
7. ESP shell 当前自动写 .vscode/settings.json。迁为显式配置命令或模板，保留用户设置并说明需要变更的字段。
8. SEGGER 当前提供 steam-run 和手动 J-Link 安装的 launcher。支持矩阵标为外部安装适配；不能声明已提供 Embedded Studio 或完整 SDK。
9. LuaTools 下载地址为 last，且用户可写副本可自更新。寻找稳定版本源；找不到时明确固定 hash 下载失效及运行副本版本漂移的限制。
10. 对闭源工具逐项核对获取和再分发条件。公共缓存仅上传允许再分发的结果；记录需要接受条款、登录或本地提供文件的包。
11. 迁移源码前核对来源仓库及上游许可；仓库自身许可证在确认权利范围后单独选择，不能将厂商安装物统一声明为本项目许可。

## CI、更新和缓存

PR：格式与求值检查、元数据检查、变更包构建、无需硬件的启动检查。对各工具采用实际支持的 --help/--version 命令与退出码，避免启动串口或烧录操作。

交叉工具链：编译最小 bare-metal 或 Linux 示例，以 readelf 等检查目标架构；根据各环境实际契约设置编译参数，不能只验证 PATH 中存在命令。

ESP：至少执行一个固定最小项目的配置和构建，记录目标芯片与 IDF 版本。大型构建控制并发和磁盘占用，优先使用 CI 执行。

硬件检查：串口、USB 权限、烧录和调试采用单独手工验证清单，记录设备型号和版本。CI 构建通过不标为硬件验证通过。

更新：定期查询上游并创建 PR，更新版本、固定提交与 hash。SDK/编译器按兼容组合验证后合并；首次不启用无条件自动合并。

缓存：优先评估托管 Nix 缓存服务，确定账号、存储及访问条件后接入。可信分支构建完成再上传；fork PR 不获取发布凭据。不得提交凭据到仓库。

## NixOS Search 3rd-party Flakes 收录

GitHub 公开仓库可以被用户直接以 flake URL 引用，但不自动进入 NixOS Search。

完成可用包和完整许可元数据后，先测试：

```bash
nix run github:nixos/nixos-search#flake-info -- \
  --json flake github:ZiYyyun/embedded-toolchains.nix
```

通过后向 NixOS/nixos-search 的 flakes/manual.toml 提交 PR，申请 **3rd-party Flakes** 索引收录。是否收录由上游决定；默认 nixpkgs 包搜索需要另外向 nixpkgs 提交软件包。

索引可能拒绝仅重复 nixpkgs 的包集合，应突出独立包和实际厂商适配价值。求值不得依赖 IFD；受限包不能阻断整个公共包集索引。devShell 不作为独立软件包搜索收录的替代品。

## 实施阶段与验收

### P0：仓库与计划

- [x] 创建独立本地 Git 仓库。
- [x] 根据现有工作区编写迁移清单与本计划。
- [x] 公开发布 GitHub 仓库并推送初始文档。

### P1：提取与复现

- [x] 创建 flake.nix/flake.lock，固定迁移基线输入。
- [x] 提取共享 helper 和十个开发环境，复制必要脚本及补丁。
- [x] 拆分三个 LuatOS 原生包并迁移可选 Wine 包。
- [ ] 完成固定源、元数据、命令入口及显式初始化整理。

验收：新仓库不引用旧仓库路径；十个 shell 可以求值，支持的独立包构建及启动检查通过；干净用户环境无需个人配置即可使用；受限工具报告清晰的安装前提。

### P2：验证与发布设施

- [ ] 添加按包/平台运行的 CI 与最小编译检查。
- [ ] 编写支持矩阵、快速开始、厂商限制与手工硬件检查流程。
- [ ] 接入允许再分发的公共缓存。
- [ ] 增加定期更新 PR 工作流。

验收：核心工具编译检查通过，缓存能被独立机器使用，发布构建来源与版本可追溯。未验证的平台和硬件操作明确标记。

### P3：原仓库接入

- [ ] 在 ZiYyun-NixOSConfiguration 添加新 flake input。
- [ ] 原有十个 devShell 名称转接到新仓库。
- [ ] 检查 LuaTools 与 LuatOS 包是否还有其他消费者，并同步切换。
- [ ] 完成等价验证后清理重复实现，更新原仓库文档。

验收：原有 nix develop .#stm 等使用入口可用；系统求值通过；不改动无关主机配置和已有未提交修改。开发 shell 使用本仓库锁定依赖；overlay 使用调用方 pkgs 时单独说明兼容性和缓存差异。

### P4：可发现性与扩展

- [ ] 验证 flake-info 兼容性，提交 Flakes 索引收录 PR。
- [ ] 增加最小项目模板。
- [ ] 逐包验证 aarch64-linux，并选择合适的独立工具贡献到 nixpkgs。

验收：索引检查可执行且结果完整；模板可生成并构建最小项目；新增平台有实际构建证据。

## 参考资料

- 参考仓库：https://github.com/numtide/llm-agents.nix
- 搜索收录流程与标准：https://github.com/NixOS/nixos-search#adding-flakes
- 原仓库嵌入式文档：https://github.com/ZiYyyun/ZiYyun-NixOSConfiguration/blob/main/wiki/Dev-Embedded-Toolchains.md
- ESP 上游适配：https://github.com/mirrexagon/nixpkgs-esp-dev

## 首批实现进展

独立 flake 与十个 shell 已在禁止 IFD 的条件下通过完整求值。luatool、luatos-utils、jieli-setup、riscv64-compat 已构建；ARM/RISC-V 最小对象编译与别名启动检查通过。ESP 使用固定版本的本地工具清单消除上游 IFD；编辑器配置命令已验证保留用户设置与备份保护。

CI 已添加基础求值及构建检查。luatos-cli 构建、flake-info 兼容性验证、GUI 与硬件验证状态见 docs/support.md。搜索目标固定为 3rd-party Flakes，申请片段和流程见 docs/search-index.md。尚未提交收录 PR、配置缓存或切换原系统仓库。

首批补充：实际镜像生成测试复现并修复了上游 mkscriptbin 路径内存分配少一个字节的问题，同时修正空目录错误信息的格式符。新增运行回归检查并通过。首次远端 CI 已成功。luatos-cli 构建及 flake-info 仍待依赖获取完成后重新验证；本轮已中止对应耗时任务。

## 收录前验证进展

Rust CLI 已在 CI 中完成真实构建和 --help 检查（提交 8dadf01）。工作流现包含禁止 IFD 的求值、脚本镜像生成、交叉编译、Rust CLI 和官方 flake-info 检查；后者使用公开 GitHub 提交引用并保存 JSON artifact。README 已加入项目头图及厂商/主控与工具链对照表。最新结果以 Actions 为准，收录申请只在提交对应的 CI 全绿后发起。

许可核查：docs/licensing.md 记录已核实的上游条款与证据。自有 helper 尚未获得开源授权，保留索引申请并如实标记 unfree；不把杰理无需激活 license 文件误解为二进制再分发授权。开源原生包随安装结果保留许可证文本。CI 对全部索引记录检查许可非空及 package_problems 为空。

## 乐鑫图形工具（2027-01-02）

新增 `eim` 0.23.4 与 `espressif-ide` 4.5.0 独立包，加入 `esp` 环境并同步中英日法 README。使用官方固定校验值的 Linux 发布物及应用专用 FHS 环境；前端无需用户运行 npm，Python / pip / venv 与原生库由 Nix 提供。两个包已在本地构建；EIM 官方向导的系统与 Python 检查、IDE Java / 插件清单 / GUI 工作区，以及 IDE 启动 EIM 的联动均通过。新增 CI `esp-gui` job 运行构建和子进程检查。完整 SDK 安装、固件编译和硬件验证仍未执行；用法与维护期限见 [说明](docs/esp-gui.md)。
