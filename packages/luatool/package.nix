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
  pname = "luatool";
  version = "unstable-2019-01-29";
  src = fetchFromGitHub {
    owner = "kicer";
    repo = "luatool";
    rev = "d4bd0fe32ee5783f25e2418c1c19a5a9dab58c83";
    sha256 = "sha256-hxdLzJrZXgTdXST9JPAF+PlUlx0/ZHsL/9TDk2a9Mwg=";
  };
  dontBuild = true;
  installPhase = ''
    install -Dm644 ${../../third-party-licenses/GPL-2.0.txt} "$out/share/licenses/luatool/GPL-2.0.txt"
    install -Dm644 ${../../third-party-licenses/GPL-3.0.txt} "$out/share/licenses/luatool/GPL-3.0.txt"
    install -Dm644 LICENSE "$out/share/licenses/luatool/LICENSE"
    mkdir -p $out/bin $out/lib/luatool
    cp -r luatool $out/lib/
    cat > $out/bin/luatool <<EOF
    #!/usr/bin/env bash
    exec ${pythonEnv}/bin/python3 $out/lib/luatool/luatool.py "\$@"
    EOF
    chmod +x $out/bin/luatool
  '';
  meta = {
    description = "LuatOS serial flashing utility";
    homepage = "https://github.com/kicer/luatool";
    # LICENSE is LGPLv3, while luatool.py retains GPLv2-or-later.
    # Preserve both upstream notices rather than discarding the file header.
    license = [
      lib.licenses.gpl2Plus
      lib.licenses.lgpl3Only
    ];
    platforms = lib.platforms.linux;
    mainProgram = "luatool";
  };
}
