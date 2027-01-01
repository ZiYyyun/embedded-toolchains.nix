{ pkgs }:
let
  eim = import ./eim/package.nix { inherit pkgs; };
in
{
  inherit eim;
  espressif-ide = import ./espressif-ide/package.nix {
    inherit pkgs eim;
  };
  luatool = pkgs.callPackage ./luatool/package.nix { };
  luatos-utils = pkgs.callPackage ./luatos-utils/package.nix { };
  luatos-cli = pkgs.callPackage ./luatos-cli/package.nix { };
  luatools = pkgs.callPackage ./luatools/package.nix { };
  riscv64-compat =
    pkgs.runCommand "riscv64-unknown-elf-compat"
      {
        meta.description = "Compatibility aliases for the selected RISC-V embedded compiler";
        # No license was granted for repository-owned helper code.
        meta.license = pkgs.lib.licenses.unfree;
        meta.platforms = pkgs.lib.platforms.linux;
      }
      ''
        mkdir -p "$out/bin"
        for exe in ${pkgs.pkgsCross.riscv64-embedded.stdenv.cc}/bin/riscv64-none-elf-* ${pkgs.pkgsCross.riscv64-embedded.stdenv.cc.bintools}/bin/riscv64-none-elf-*; do
          [ -e "$exe" ] || continue
          name=$(basename "$exe")
          ln -sf "$exe" "$out/bin/''${name/riscv64-none-elf-/riscv64-unknown-elf-}"
        done
      '';
  jieli-setup = pkgs.writeShellApplication {
    name = "jieli-setup";
    runtimeInputs = with pkgs; [
      bash
      coreutils
      curl
      file
      git
      gnutar
      gzip
      unzip
      xz
    ];
    # Extracted interactive vendor script; tighten linting separately.
    checkPhase = "bash -n $target";
    text = ''
      exec bash ${../scripts/jieli-setup.sh} "$@"
    '';
    meta = {
      description = "Jieli setup helper (vendor toolchain and SDKs not included)";
      longDescription = "Downloads vendor files only when explicitly run by the user. The helper contains no vendor compiler, SDK or firmware; their licenses remain separate.";
      homepage = "https://github.com/ZiYyyun/embedded-toolchains.nix";
      mainProgram = "jieli-setup";
      # The owner has not granted an open-source license for this helper.
      license = pkgs.lib.licenses.unfree;
      platforms = pkgs.lib.platforms.linux;
    };
  };
}
