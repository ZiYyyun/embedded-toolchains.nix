# 来源与许可

本仓库初次提取自 ZiYyyun/ZiYyun-NixOSConfiguration，基线提交 `3a626abb5111baf60deab7bc00fd6e6cc5556ed6`，提取日期 2026-12-28。源仓库嵌入式文件当时无未提交修改。

迁移范围见 ../plan.md。保留原有实现注释，公共封装另作必要整理。源配置仓库未发现根目录 LICENSE；本仓库暂不授予统一开源许可证，待作者确认。第三方源代码、SDK、二进制各自遵循上游许可。已核对 luatool 固定提交的根 LICENSE（LGPL-3.0）及主 Python 文件头（GPL-2.0-or-later）及 luatos-utils 固定提交的 LICENSE（MIT）。luatos-cli 固定提交的 LICENSE 为 MIT（Wendal Chen，2026）。其余第三方工具保持各自上游元数据；闭源工具再分发条件仍需逐项确认。

仓库自有 helper 未获开源授权，按 Nix 的 unfree 分类标记；不代表杰理工具链的许可。详见 [许可核查](licensing.md)。
