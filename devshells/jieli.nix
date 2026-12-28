# 杰理 AC63/AC69/AC79/AC792/AC82N 编译环境。
# 官方工具链闭源、不在 nixpkgs，由 jieli-setup.sh 装到用户目录；Linux 只能编译，烧录需 Windows 工具。
{ pkgs, ... }:
let
  embeddedPackages = import ../lib/embedded-packages.nix { inherit pkgs; };
  mkEmbeddedMcuShell = import ../lib/embedded-mcu-shell.nix;
in
mkEmbeddedMcuShell {
  inherit pkgs;
  name = "jieli";
  packages = embeddedPackages.jieli ++ [
    (import ../packages { inherit pkgs; }).jieli-setup
  ];
  env = {
    CHIP_VENDOR = "Zhuhai Jieli Technology (杰理)";
    TARGET_ARCH = "AC63/AC69(私有DSP) / AC79/AC792(Cortex-M33) / AC82N";
  };
  tools = [
    "make (SDK 顶层 Makefile 编译)"
    "python3 (SDK 固件生成脚本)"
    "host gcc + clangd"
    "串口: picocom/minicom/screen"
    "显式执行 jieli-setup: 工具链下载解压 + SDK 交互克隆"
  ];
  libraries = [ ];
  versionCommands = [
    {
      name = "make";
      bin = "make";
      command = "make --version";
    }
    {
      name = "python3";
      bin = "python3";
      command = "python3 --version";
    }
    {
      name = "jieli-clang";
      bin = "clang";
      command = "clang --version";
    }
  ];
  message = "杰理 SDK 编译：进入 SDK 根目录执行 make。Linux 只支持编译，烧录用 Windows 工具（可试 Wine）。";
  # 以子进程运行，避免脚本代码被折叠进 history。
  extraShellHook = ''
    ulimit -n 8096
    export JL_HOME="''${JL_HOME:-$HOME/.local/share/jieli}"
    export SDK_DIR="''${SDK_DIR:-$HOME/dev/jieli}"
    if [ -f "$JL_HOME/env.sh" ]; then
      source "$JL_HOME/env.sh"
    fi
    # SDK navigation is explicit via jcd; shell entry never downloads or changes directory.
    source ${../scripts/jieli-hook.sh}
  '';
}
