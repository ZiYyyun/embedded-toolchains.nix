{ pkgs, tools }:
{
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
