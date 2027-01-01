{
  description = "Embedded development packages, toolchains and vendor SDK integrations";
  inputs = {
    nixpkgs.url = "git+https://mirrors.tuna.tsinghua.edu.cn/git/nixpkgs.git?ref=nixos-26.05";
    # Preserve the known working ESP-IDF dependency set during extraction.
    nixpkgs-esp.url = "https://codeload.github.com/NixOS/nixpkgs/tar.gz/b6018f87da91d19d0ab4cf979885689b469cdd41";
    nixpkgs-esp-dev.url = "https://codeload.github.com/mirrexagon/nixpkgs-esp-dev/tar.gz/5287d6e1ca9e15ebd5113c41b9590c468e1e001b";
    nixpkgs-esp-dev.inputs.nixpkgs.follows = "nixpkgs-esp";
    nixpkgs-esp-dev.inputs.flake-utils.follows = "flake-utils";
    flake-utils.url = "https://codeload.github.com/numtide/flake-utils/tar.gz/11707dc2f618dd54ca8739b309ec4fc024de578b";
  };
  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-esp,
      nixpkgs-esp-dev,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "luatools"
            "jieli-setup"
            "riscv64-unknown-elf-compat"
            "rkboot"
            "rkbin"
          ];
      };
      mkPackages = pkgs: import ./packages { inherit pkgs; };
      tools = mkPackages pkgs;
      espPkgs = import nixpkgs-esp {
        inherit system;
        overlays = [
          nixpkgs-esp-dev.overlays.default
          (import ./overlays/esp-no-ifd.nix)
        ];
        config.permittedInsecurePackages = [ "python3.13-ecdsa-0.19.1" ];
      };
      shell = name: import (./devshells + "/${name}.nix") { inherit pkgs; };
    in
    {
      packages.${system} = tools;
      overlays.default = final: prev: { embeddedTools = mkPackages final; };
      devShells.${system} =
        nixpkgs.lib.genAttrs [
          "stm"
          "nordic"
          "segger"
          "luatos"
          "jieli"
          "arm32"
          "arm64"
          "allwinner"
          "rockchip"
        ] shell
        // {
          esp = import ./devshells/esp.nix {
            pkgs = espPkgs;
            eim = tools.eim;
            espressif-ide = tools.espressif-ide;
            mkEmbeddedMcuShell = import ./lib/embedded-mcu-shell.nix;
          };
        };
      checks.${system} = import ./checks { inherit pkgs tools; };
      formatter.${system} = pkgs.nixfmt;
    };
}
