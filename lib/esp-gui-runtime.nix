{
  pkgs,
  packages,
  extraProfile ? "",
}:
{
  # The official binary has no Nix RPATH; include GTK/WebKit's runtime closure.
  includeClosures = true;
  targetPkgs =
    p:
    with p;
    [
      bashInteractive
      coreutils
      findutils
      gnugrep
      gnused
      gawk
      which
      git
      wget
      curl
      cacert
      flex
      bison
      gperf
      ccache
      cmake
      ninja
      gnumake
      gcc
      pkg-config
      dfu-util
      unzip
      gnutar
      gzip
      xz
      zstd
      (python3.withPackages (ps: [
        ps.pip
        ps.virtualenv
      ]))
      gtk3
      webkitgtk_4_1
      glib-networking
      gsettings-desktop-schemas
      hicolor-icon-theme
      adwaita-icon-theme
      dejavu_fonts
      libffi
      openssl
      libusb1
      libgcrypt
      glib
      pixman
      SDL2
      libslirp
      stdenv.cc.cc.lib
      zlib
      ncurses
      expat
      bzip2
      udev
      xdg-utils
    ]
    ++ packages;
  profile = ''
    # Do not inherit an unrelated nix develop Python environment.
    unset PYTHONHOME PYTHONPATH
    export GIO_EXTRA_MODULES=${pkgs.glib-networking}/lib/gio/modules
  ''
  + extraProfile;
}
