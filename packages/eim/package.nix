{ pkgs }:
let
  inherit (pkgs) lib;
  version = "0.23.4";
  meta = {
    description = "Espressif ESP-IDF Installation Manager with graphical and command-line interfaces";
    homepage = "https://github.com/espressif/idf-im-ui";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "eim";
  };
  unwrapped = pkgs.stdenvNoCC.mkDerivation {
    pname = "eim-unwrapped";
    inherit version meta;
    src = pkgs.fetchurl {
      url = "https://github.com/espressif/idf-im-ui/releases/download/v${version}/eim-gui-linux-x64.deb";
      hash = "sha256-K6tndTVwQhNZPjBQ6wS+XmfqeOl8VNAptpTCZOG9HRw=";
    };
    nativeBuildInputs = [ pkgs.dpkg ];
    unpackPhase = ''
      runHook preUnpack
      dpkg-deb -x "$src" .
      runHook postUnpack
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -r usr/bin usr/lib usr/share "$out/"
      install -Dm644 ${./LICENSE} "$out/share/licenses/eim/LICENSE"
      runHook postInstall
    '';
    # Both EIM and the toolchains it downloads run inside the FHS environment.
    dontFixup = true;
  };
  runtime =
    (import ../../lib/esp-gui-runtime.nix {
      inherit pkgs;
      packages = [ unwrapped ];
      extraProfile = ''
        export GST_PLUGIN_PATH_1_0=${unwrapped}/lib/eim/gstreamer-1.0
      '';
    })
    // {
      inherit version;
    };
  shell = pkgs.buildFHSEnv (
    runtime
    // {
      pname = "eim-shell";
      runScript = "bash";
    }
  );
in
pkgs.buildFHSEnv (
  runtime
  // {
    pname = "eim";
    inherit meta;
    runScript = "/usr/bin/eim";
    extraInstallCommands = ''
      ln -s ${shell}/bin/eim-shell "$out/bin/eim-shell"
      mkdir -p "$out/share"
      cp -r ${unwrapped}/share/. "$out/share/"
      substituteInPlace "$out/share/applications/eim.desktop" \
        --replace-fail 'Exec=eim' "Exec=$out/bin/eim"
    '';
    passthru = { inherit unwrapped; };
  }
)
