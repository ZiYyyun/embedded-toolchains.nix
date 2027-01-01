# 乐鑫官方图形工具

主机：`x86_64-linux`。两个包均固定官方 Linux 发布物及 SHA-256，保留原有组件和许可文件。

| 包 / 命令 | 版本 | 用途 |
| --- | --- | --- |
| `eim` | 0.23.4 | ESP-IDF Installation Manager，GUI / CLI 安装与管理 SDK |
| `espressif-ide` | 4.5.0 | 基于 Eclipse CDT 的完整 IDE，含官方 Java 25 运行时 |

```bash
nix run github:ZiYyyun/embedded-toolchains.nix#eim
nix run github:ZiYyyun/embedded-toolchains.nix#espressif-ide
```

`nix develop .#esp` 也提供两个命令。原有 Nix 管理的 ESP-IDF 保持锁定；EIM 管理的是用户显式安装的另一套 SDK，不替换 Nix store 内的 SDK。

## 依赖与 SDK 使用

- EIM 官方二进制包含编译好的 Vue 前端，无需在用户目录运行 npm / yarn。Python、pip、venv、Git、CMake、Ninja 以及 GTK/WebKit 运行库由包提供。
- 两个程序通过各自的 `buildFHSEnv` 启动，为 SDK 下载的普通 Linux 编译器和 Python 扩展提供动态链接器及运行库。需要允许非特权用户命名空间；不要求启用全局 nix-ld。
- EIM 下载的 SDK 不属于 Nix 的可复现构建闭包。网络、SDK 版本与第三方组件许可仍由用户选择；启动 GUI 不会自动安装 SDK。
- IDE 配置保存在 `${XDG_CONFIG_HOME:-$HOME/.config}/espressif-ide/4.5.0/configuration`，工作区由 Eclipse 选择，不写 Nix store。安装插件时建议使用用户安装位置；未验证原地更新整个 IDE。

使用 EIM 安装的 SDK 编译项目时，先进入同一个兼容环境：

```bash
nix shell github:ZiYyyun/embedded-toolchains.nix#eim
# 在这个 shell 中选择由 EIM 安装的版本，并启动 SDK 环境：
eim-shell
eim list
eim shell
# SDK 环境内：idf.py build
```

也可在 IDE 的 ESP-IDF Manager 中选择安装的 SDK。“Manage ESP-IDF Versions”会从 PATH 找到随包提供的固定版本 EIM；此入口已在本地实测打开。该流程与仓库原有 `esp-configure-vscode` 配置的 Nix SDK 分开使用。

## 验证边界

2027-01-02 本地 NixOS：EIM 包实际构建、CLI、空安装列表、Python pip / venv / SSL / ctypes、标准 FHS 动态链接器程序运行通过。独立 Xvfb 会话中欢迎页、安装模式页面和自定义安装向导正常渲染；官方 Prerequisites Check 和 Python Sanity Check 通过，进入芯片选择页。

IDE 实际构建通过；内置 Java 25 启动及 headless 插件清单检查通过，包含 `com.espressif.idf.product/4.5.0`。独立 Xvfb 会话中欢迎页、工作区与 ESP-IDF Manager 正常显示，从 IDE 直接启动固定版本 EIM 成功。测试使用临时 HOME / XDG 目录和独立工作区，未更改用户配置；测试 JVM 限制为 2 个处理器及 1 GiB 最大堆，发行包仍保留上游内存默认值。

未执行完整 SDK 下载、固件构建、硬件烧录；未验证原生 Wayland 或 GPU 加速。无显示器的 Xvfb 测试不代表硬件图形性能测试。完整环境状态见 [支持矩阵](support.md)。

可重复检查（在 Nix 构建 sandbox 外运行）：

```bash
nix build .#eim .#espressif-ide --no-link
bash scripts/test-eim.sh "$(nix path-info .#eim)"
bash scripts/test-espressif-ide.sh "$(nix path-info .#espressif-ide)"
```

[官方 EIM 源码 / Apache-2.0](https://github.com/espressif/idf-im-ui/tree/v0.23.4) · [官方 IDE 发布 / EPL-2.0](https://github.com/espressif/idf-eclipse-plugin/releases/tag/v4.5.0)

**IDE 维护期：**官方将 4.5.0 定义为最后的功能版本，只提供严重问题与安全修复至 **2027-10-14**，不推荐用于新项目。参见[官方支持政策](https://github.com/espressif/idf-eclipse-plugin/blob/master/SUPPORT_POLICY.md)。内置 Eclipse、JRE 及其他组件保留各自许可，不把整个发行包视为单一 EPL 授权。
