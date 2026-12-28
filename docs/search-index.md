# NixOS Search 3rd-party Flakes

本项目目标是 https://search.nixos.org/flakes 的第三方 flake 索引。申请入口为 NixOS/nixos-search 的 flakes/manual.toml，按 type 和 owner 的小写字母顺序添加：

```toml
[[sources]]
type = "github"
owner = "ZiYyyun"
repo = "embedded-toolchains.nix"
```

准备事项：完整包元数据、独立仓库可用性、禁止 IFD 的求值、flake-info 输出检查、许可核对。上游 PR 的提交、审核和最终被索引是不同阶段。收录状态见 [上游 PR 列表](https://github.com/NixOS/nixos-search/pulls?q=is%3Apr+embedded-toolchains.nix)。

```bash
nix run github:NixOS/nixos-search#flake-info -- \
  --json flake github:ZiYyyun/embedded-toolchains.nix
```

ESP 上游默认在求值时读取 fetchSubmodules 的 src/tools/tools.json。本仓库通过 overlays/esp-no-ifd.nix 为工具选择提供同版本本地清单，避免为读取清单先构建 ESP-IDF 源码。完整 SDK 仍由上游固定 hash 的 fetcher 在构建时获取。

vendor/esp-idf/tools.json 来自 ESP-IDF v5.5.2 的 tools/tools.json，提交记录在同目录 revision，许可在 LICENSE。更新 IDF 必须同时更新 manifest 和对应来源记录，不能混用不同版本。

参考：https://github.com/NixOS/nixos-search#adding-flakes

CI 对每次提交运行官方 flake-info，并保存 JSON artifact。工具的来源枚举不接受 path:，因此验证使用 github:ZiYyyun/embedded-toolchains.nix/<commit>。CI 全绿后才提交收录 PR。
