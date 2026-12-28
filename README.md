# embedded-toolchains.nix

面向嵌入式开发的 Nix 软件包、开发环境和厂商 SDK 适配集合。

项目处于规划阶段；现有实现来源于 [ZiYyun-NixOSConfiguration](https://github.com/ZiYyyun/ZiYyun-NixOSConfiguration)，尚未迁移到本仓库。

详细范围、代码来源、实施顺序和验收标准见 [plan.md](plan.md)。

计划覆盖 STM32、ESP32、Nordic、SEGGER、LuatOS、杰理、ARM32/ARM64 Linux、全志和瑞芯微。首批独立软件包包括 luatool、luatos-utils、luatos-cli，以及可选的 LuaTools Wine 封装。

> 当前尚未提供 flake.nix，不能直接运行 nix develop / nix run。
