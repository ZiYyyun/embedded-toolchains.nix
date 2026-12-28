{ pkgs }:
{
  luatool = pkgs.callPackage ./luatool/package.nix { };
  luatos-utils = pkgs.callPackage ./luatos-utils/package.nix { };
  luatos-cli = pkgs.callPackage ./luatos-cli/package.nix { };
  luatools = pkgs.callPackage ./luatools/package.nix { };
  riscv64-compat =
    pkgs.runCommand "riscv64-unknown-elf-compat"
      {
        meta.description = "Compatibility aliases for the selected RISC-V embedded compiler";
        meta.license = pkgs.lib.licenses.mit;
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
    meta.description = "Explicit installer and SDK selector for Jieli development";
  };
}
