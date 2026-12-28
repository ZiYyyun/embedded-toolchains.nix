{
  lib,
  pkgs,
  fetchFromGitHub,
  python3,
}:
let
  pythonEnv = python3.withPackages (ps: [ ps.pyserial ]);
in
pkgs.rustPlatform.buildRustPackage {
  pname = "luatos-cli";
  version = "unstable-2026-08-24";
  src = pkgs.fetchgit {
    url = "https://gitee.com/openLuat/luatos-cli.git";
    rev = "55fa339cc61c94968de5f33d6c12cb0b13f19cdd";
    hash = "sha256-PYURrZA0Xp8L25wPBZun7RbRmcvXVKt2dxVSYhArUT4=";
  };
  # serialport 依赖 libudev；cargoHash 由首次构建报错给出。
  nativeBuildInputs = [ pkgs.pkg-config ];
  buildInputs = [ pkgs.udev ];
  cargoHash = "sha256-APiPBzzC0zBGJnpWN0Q+jiXCxOyTd19hwC+RApBJ84M=";
  # 仓库自带 .cargo/config.toml 把 crates-io 换成 ustc 镜像，会覆盖 nixpkgs 的
  # vendored-sources，--offline 构建报 no matching package，故删掉。
  postPatch = ''
    rm -f .cargo/config.toml
  '';
  # 测试需串口/网络设备，构建环境跑不了。
  doCheck = false;
  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/luatos-cli/LICENSE"
  '';
  meta = with lib; {
    description = "LuatOS CLI - multi-chip flashing/log/project tool (Air780EPM etc.)";
    homepage = "https://gitee.com/openLuat/luatos-cli";
    license = licenses.mit;
    mainProgram = "luatos-cli";
    platforms = platforms.linux;
  };
}
