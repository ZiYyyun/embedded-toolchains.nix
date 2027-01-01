{ pkgs, eim }:
let
  inherit (pkgs) lib;
  version = "4.5.0";
  meta = {
    description = "Espressif's Eclipse-based IDE for ESP-IDF development";
    homepage = "https://github.com/espressif/idf-eclipse-plugin";
    license = [
      lib.licenses.epl20
      (
        lib.licenses.gpl2Only
        // {
          spdxId = "GPL-2.0-only WITH Classpath-exception-2.0";
          fullName = "GNU GPL v2 only with the Classpath exception 2.0";
          url = "https://openjdk.org/legal/gplv2+ce.html";
        }
      )
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "espressif-ide";
  };
  unwrapped = pkgs.stdenvNoCC.mkDerivation {
    pname = "espressif-ide-unwrapped";
    inherit version meta;
    src = pkgs.fetchurl {
      urls = [
        "https://dl.espressif.cn/dl/idf-eclipse-plugin/ide/Espressif-IDE-${version}-linux.gtk.x86_64.tar.gz"
        "https://dl.espressif.com/dl/idf-eclipse-plugin/ide/Espressif-IDE-${version}-linux.gtk.x86_64.tar.gz"
      ];
      hash = "sha256-3ShlwB3RakTA6e9EGkfKqw+D4tsXRSkAbt6iki+Mr6c=";
    };
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/opt/espressif-ide"
      cp -r . "$out/opt/espressif-ide/"
      install -Dm644 ${./LICENSE.md} "$out/share/licenses/espressif-ide/LICENSE.md"
      runHook postInstall
    '';
    # Keep the official JRE and all bundled component notices intact.
    dontFixup = true;
  };
  desktop = pkgs.makeDesktopItem {
    name = "espressif-ide";
    desktopName = "Espressif-IDE";
    comment = "ESP-IDF development environment";
    exec = "espressif-ide";
    icon = "espressif-ide";
    categories = [
      "Development"
      "IDE"
    ];
  };
  runtime = import ../../lib/esp-gui-runtime.nix {
    inherit pkgs;
    packages = [
      unwrapped
      eim.unwrapped
      pkgs.libsecret
      pkgs.libxtst
    ];
    extraProfile = ''
      export GST_PLUGIN_PATH_1_0=${eim.unwrapped}/lib/eim/gstreamer-1.0
    '';
  };
in
pkgs.buildFHSEnv (
  runtime
  // {
    pname = "espressif-ide";
    inherit version meta;
    runScript = pkgs.writeShellScript "espressif-ide-start" ''
      config="''${XDG_CONFIG_HOME:-$HOME/.config}/espressif-ide/${version}/configuration"
      mkdir -p "$config"
      exec ${unwrapped}/opt/espressif-ide/espressif-ide -configuration "$config" "$@"
    '';
    extraInstallCommands = ''
      mkdir -p "$out/share/applications" "$out/share/pixmaps" "$out/share/licenses/espressif-ide"
      cp ${unwrapped}/share/licenses/espressif-ide/LICENSE.md "$out/share/licenses/espressif-ide/"
        cp ${desktop}/share/applications/* "$out/share/applications/"
        substituteInPlace "$out/share/applications/espressif-ide.desktop" \
          --replace-fail 'Exec=espressif-ide' "Exec=$out/bin/espressif-ide"
        ln -s ${unwrapped}/opt/espressif-ide/icon.xpm "$out/share/pixmaps/espressif-ide.xpm"
    '';
    passthru = { inherit unwrapped; };
  }
)
