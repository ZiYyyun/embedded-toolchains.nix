{ pkgs, tools }:
{
  luatos-cli-help = pkgs.runCommand "luatos-cli-help" { } ''
    test -s ${tools.luatos-cli}/share/licenses/luatos-cli/LICENSE
    ${tools.luatos-cli}/bin/luatos-cli --help > "$out"
    grep -qi 'usage' "$out"
  '';
  luatool-help = pkgs.runCommand "luatool-help" { } ''
    test -s ${tools.luatool}/share/licenses/luatool/LICENSE
    ${tools.luatool}/bin/luatool --help > "$out"
    grep -qi 'usage' "$out"
  '';
  # Exercise the real image builder using a small Lua script and its output.
  script-image = pkgs.runCommand "luatos-script-image" { } ''
    test -s ${tools.luatos-utils}/share/licenses/luatos-utils/LICENSE
    mkdir scripts
    echo 'print("embedded smoke")' > scripts/main.lua
    ${tools.luatos-utils}/bin/mkscriptbin scripts
    test -s script.bin
    grep -aq 'embedded smoke' script.bin
    cp script.bin "$out"
  '';
  # This creates actual target object files; it does not require hardware.
  cross-compilers =
    pkgs.runCommand "embedded-cross-compilers"
      {
        nativeBuildInputs = [ pkgs.binutils ];
      }
      ''
        mkdir -p "$out"
        echo 'int embedded_smoke(void) { return 42; }' > smoke.c
        ${pkgs.pkgsCross.arm-embedded.stdenv.cc}/bin/arm-none-eabi-gcc -ffreestanding -c smoke.c -o "$out/arm.o"
        ${pkgs.pkgsCross.riscv64-embedded.stdenv.cc}/bin/riscv64-none-elf-gcc -ffreestanding -c smoke.c -o "$out/riscv.o"
        readelf -h "$out/arm.o" | grep 'Machine:.*ARM'
        readelf -h "$out/riscv.o" | grep 'Machine:.*RISC-V'
      '';
  compiler-alias = pkgs.runCommand "embedded-compiler-alias" { } ''
    ${tools.riscv64-compat}/bin/riscv64-unknown-elf-gcc --version > "$out"
  '';
}
