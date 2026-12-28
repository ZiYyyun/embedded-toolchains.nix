{
  lib,
  pkgs,
  fetchFromGitHub,
  python3,
}:
let
  pythonEnv = python3.withPackages (ps: [ ps.pyserial ]);
in
pkgs.stdenv.mkDerivation {
  pname = "luatos-utils";
  version = "unstable-2023-03-16";
  src = fetchFromGitHub {
    owner = "cjacker";
    repo = "luatos-utils";
    rev = "96627486bcd3eafebfa8687f51db714f67c12e0c";
    sha256 = "sha256-eJCLEUgU2hkQDTigdM7pmHYErpof6wUvZSp83sNPOlI=";
  };
  patches = [ ./fix-path-allocation.patch ];
  nativeBuildInputs = [ pkgs.gcc ];
  buildPhase = ''
    gcc -O2 -o mkscriptbin utils/mkscriptbin.c
  '';
  installPhase = ''
    install -Dm644 LICENSE "$out/share/licenses/luatos-utils/LICENSE"
    mkdir -p $out/bin
    cp mkscriptbin $out/bin/
  '';
  meta = {
    description = "LuatOS script image creation utility";
    homepage = "https://github.com/cjacker/luatos-utils";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "mkscriptbin";
  };
}
