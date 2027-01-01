# ESP32 devShell，pkgs 必须由 flake 传入（nixpkgs 25.11 + nixpkgs-esp overlay，
# esp-idf-full 依赖 python310），`nix develop esp.nix` 会失败。
{
  pkgs,
  mkEmbeddedMcuShell,
  eim,
  espressif-ide,
}:

let
  embeddedPackages = import ../lib/embedded-packages.nix { inherit pkgs; };
in
mkEmbeddedMcuShell {
  inherit pkgs;
  name = "esp";
  packages = [
    eim
    espressif-ide
    pkgs.esp-idf-full
    (pkgs.writeShellScriptBin "esp-configure-vscode" ''
      exec ${pkgs.python3}/bin/python3 ${../scripts/esp-configure-vscode.py} "$IDF_PATH"
    '')
  ]
  ++ embeddedPackages.esp;
  tools = [
    "eim (official ESP-IDF installation manager GUI / CLI)"
    "espressif-ide (official Eclipse-based IDE)"
    "idf.py (ESP-IDF framework)"
    "esptool / espflash / platformio (flashing)"
    "openocd / probe-rs / dfu-util (debug)"
    "cmake / ninja / pkg-config (build)"
    "clangd (LSP, VSCode C/C++ 补全)"
    "minicom / picocom / screen (serial)"
  ];
  versionCommands = [
    {
      name = "idf.py";
      bin = "idf.py";
      command = "idf.py --version";
    }
    {
      name = "esptool.py";
      bin = "esptool.py";
      command = "esptool.py version";
    }
    {
      name = "espflash";
      bin = "espflash";
      command = "espflash --version";
    }
    {
      name = "pio";
      bin = "pio";
      command = "pio --version";
    }
    {
      name = "cmake";
      bin = "cmake";
      command = "cmake --version";
    }
    {
      name = "clangd";
      bin = "clangd";
      command = "clangd --version";
    }
    {
      name = "openocd";
      bin = "openocd";
      command = "openocd --version";
    }
  ];
  message = "ESP32 unified shell: ESP-IDF + flashing/serial/debug tools. Usage: idf.py create-project <name>; idf.py set-target esp32c3; idf.py build; idf.py flash monitor; or esptool.py --port /dev/ttyUSB0 write_flash 0x0 build/xxx.bin";
  # Editor settings are configured explicitly with esp-configure-vscode.
}
