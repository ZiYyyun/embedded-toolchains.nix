# 许可核查与发布边界

核查日期：2026-12-28。下面记录核实到的许可和当前发布方式；未找到再分发授权的部分不声明为可再分发。

乐鑫 GUI 补充核查：2027-01-02。

## 结论

本仓库发布 Nix 表达式、辅助脚本和第三方工具的获取方式。搜索收录展示元数据，不等于获得厂商工具的分发权，也不等于 NixOS 项目背书。当前不托管厂商安装包，不提供这些安装包或受限产物的二进制缓存。

仓库自有封装/辅助脚本尚未由权利人授予统一开源许可。按 GitHub 的说明，公开仓库不自动成为开源项目。因此 jieli-setup 和 riscv64-compat 暂按 Nix 的 unfree 分类标记，不继续使用没有授权依据的 MIT 标记。此标记用于表达当前的权限边界，不是新增授权或对厂商许可的替代。以后如果决定开放自有代码，可再明确选择 MIT 等许可，第三方部分仍逐项保留原许可。

## 各组件

| 组件 | 核实到的许可 / 状态 | 当前处理 |
| --- | --- | --- |
| EIM 0.23.4 | 官方源码 LICENSE：Apache-2.0 | 固定官方 GUI deb；保存原始内容、前端资源插件与上游 LICENSE，不要求用户运行 npm |
| Espressif-IDE 4.5.0 | 乐鑫插件 EPL-2.0；内置 OpenJDK GPL-2.0-only WITH Classpath-exception-2.0；其他组件按各自声明 | 完整保留官方发行目录中的 notice、组件说明及 JRE legal，另附插件 EPL 文本；不重写为单一仓库许可 |
| luatool | 根目录 LICENSE：LGPL-3.0；luatool.py 文件头：GPL-2.0-or-later | 元数据同时列出两项，保留文件头和 LGPL、GPLv2、GPLv3 文本 |
| luatos-utils / mkscriptbin | 固定提交根目录 LICENSE：MIT | 保留上游版权与许可，随包安装 LICENSE；补丁单独保存在仓库 |
| luatos-cli | 固定 Gitee 提交 LICENSE：MIT，Wendal Chen，2026 | 保留版权与许可，随包安装 LICENSE；Rust 依赖各自许可另行适用 |
| LuaTools Windows GUI | 未核实到自由许可或再分发授权 | 保持 unfree，只从上游获取；不镜像 exe，不发布它的构建产物 |
| jieli-setup | 本仓库辅助脚本，尚无开源授权 | 保留为可索引辅助命令并标记 unfree；构建结果不含杰理编译器、SDK 或固件 |
| 杰理工具链 / SDK | 工具链可从官方获取，但未核实整体再分发授权；AC63 GitHub 仓库有 Apache-2.0 LICENSE，不能据此推及所有 SDK 和安装物 | 用户显式运行脚本后从厂商获取；SDK 的源文件、预编译库与工具链各自按实际条款使用，不在本仓库重新授权 |
| riscv64-compat | 本仓库生成的前缀别名，尚无开源授权 | helper 暂标 unfree；所指向 GCC / binutils 自身许可仍独立适用 |
| SEGGER | 外部手动安装物，具体安装版本的条款适用 | 只提供 launcher，不复制 J-Link 或 Embedded Studio 安装物 |
| ESP-IDF tools.json | 固定 v5.5.2 官方清单，Apache-2.0 许可文本已随 vendor 保存 | 不改变上游版权；更新版本时同步核对清单和许可 |
| nixpkgs 工具 | 继承所锁定 nixpkgs 各包元数据 | 不统一改成仓库许可；unfree 放行仅用于求值，不授予使用或分发权 |

## luatool 的逐文件声明

固定版本 luatool/luatool.py 第 8–10 行声明 GPL 第 2 版或更新版本，根目录 LICENSE 则为 LGPL 第 3 版。仅根据 GitHub 的仓库级许可证识别结果标为 LGPL-3.0-only 不完整。本仓库不消除这些不同声明，使用多许可证元数据列出 GPL-2.0-or-later 和 LGPL-3.0-only，并随包提供对应文本及保留原文件头。此记录不表示每个文件都可在两种许可间自由任选；按具体文件适用的原声明处理。

## 杰理的 license 文件不是开源许可证

杰理官方文档说明工具链不再需要申请并导入 license 文件。这描述激活/使用方式，并没有在该页面授予我们重新分发整套工具链的权利，不能将其解释成 MIT、Apache-2.0 或“可随意镜像”。

jieli-setup 的脚本内容与厂商安装物是不同对象：Nix 构建只生成启动脚本和普通运行依赖；工具链下载、解压与 SDK 克隆仅在用户显式运行时发生，保留厂商原有内容和条款。未找到覆盖全部安装物的明确授权，因此不上传厂商安装物，不设置 unfreeRedistributable。

## 搜索与缓存

- 向 nixos-search 的 flakes/manual.toml 提交 flake 来源，不上传厂商二进制。
- CI 验证官方 flake-info 对全部公开包生成非空许可元数据且无 package_problems。
- CI 对开源原生工具执行构建、启动与镜像回归检查；不在 CI 中运行杰理安装脚本或 GUI 安装。
- 暂不提供公共缓存；以后增加缓存时必须按输出逐项核实许可义务，尤其是闭源安装物、预编译库、GCC/binutils 及 Rust 依赖，不能仅凭仓库根许可放行。

## 证据

- [EIM 固定版本 LICENSE](https://github.com/espressif/idf-im-ui/blob/v0.23.4/LICENSE)
- [Espressif-IDE 固定版本 LICENSE](https://github.com/espressif/idf-eclipse-plugin/blob/v4.5.0/LICENSE.md)
- [OpenJDK GPLv2 + Classpath Exception](https://openjdk.org/legal/gplv2+ce.html)；官方 IDE 内置 JRE 的具体条款保存在其 `jre/legal` 目录。
- [GitHub：Licensing a repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository)
- [Nixpkgs：meta.license 与 unfree 分类](https://nixos.org/manual/nixpkgs/unstable/#sec-meta-license)
- [杰理官方：安装工具链](https://doc.zh-jieli.com/Tools/zh-cn/dev_tools/dev_env/jl_toolchain.html)
- [AC63 SDK 官方 LICENSE](https://github.com/Jieli-Tech/fw-AC63_BT_SDK/blob/master/LICENSE)（仅针对核查到的仓库，不等同于整套工具链许可）
- [luatool 固定提交 LICENSE](https://github.com/kicer/luatool/blob/d4bd0fe32ee5783f25e2418c1c19a5a9dab58c83/LICENSE)
- [luatos-utils 固定提交 LICENSE](https://github.com/cjacker/luatos-utils/blob/96627486bcd3eafebfa8687f51db714f67c12e0c/LICENSE)
- luatos-cli：packages/luatos-cli/package.nix 指向的固定提交 `55fa339cc61c94968de5f33d6c12cb0b13f19cdd`，根目录 LICENSE 已读取核对。
