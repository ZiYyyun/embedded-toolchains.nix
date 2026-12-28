{ pkgs, ... }:
let
  embeddedPackages = import ../lib/embedded-packages.nix { inherit pkgs; };
  mkEmbeddedMcuShell = import ../lib/embedded-mcu-shell.nix;
in
mkEmbeddedMcuShell {
  inherit pkgs;
  name = "nordic";
  packages = embeddedPackages.nordic;
  env = {
    CHIP_VENDOR = "Nordic";
  };
  tools = [
    "arm-none-eabi gcc"
    "probe-rs-tools"
    "openocd"
    "dfu-util"
    "serial tools"
  ];
  versionCommands = [
    {
      name = "arm-none-eabi-gcc";
      bin = "arm-none-eabi-gcc";
      command = "arm-none-eabi-gcc --version";
    }
    {
      name = "probe-rs";
      bin = "probe-rs";
      command = "probe-rs --version";
    }
    {
      name = "openocd";
      bin = "openocd";
      command = "openocd --version";
    }
  ];
  message = "Nordic core tools. nrfutil/J-Link are optional vendor tools requiring separate license setup.";
}
