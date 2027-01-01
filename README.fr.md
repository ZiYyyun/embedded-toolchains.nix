[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Français](README.fr.md)

![embedded-toolchains.nix — Outils Nix pour le développement embarqué](assets/banner.png)

| Fabricant / puce | Chaîne de compilation / outils | Environnement |
| --- | --- | --- |
| ST · STM32 | ARM GCC, OpenOCD, ST-Link, stm32flash | `stm` |
| Espressif · ESP32 / S3 / C3 | ESP-IDF, EIM, Espressif-IDE, esptool, espflash, PlatformIO | `esp` |
| Nordic · gamme nRF | ARM GCC, OpenOCD, probe-rs | `nordic` |
| Luat (合宙) · Air780EPM / Air32F103 / ESP32-C3 | luatos-cli, luatool, mkscriptbin, ARM / RISC-V GCC | `luatos` |
| Jieli · AC63 / AC69 / AC79 / AC792 / AC82N | Installation de la chaîne de compilation et du SDK du fabricant¹ | `jieli` |
| SEGGER · J-Link | Environnement de lancement de JLinkExe¹ | `segger` |
| NXP / Linux ARMv7 générique | ARMv7 GCC, UUU, U-Boot / outils de création d’images | `arm32` |
| Linux ARM64 générique | AArch64 GCC, U-Boot / outils de création d’images | `arm64` |
| Allwinner · SoC ARMv7 | ARMv7 GCC, sunxi-tools | `allwinner` |
| Rockchip · RK3568 / RK3588 | AArch64 GCC, rkdeveloptool, rkflashtool | `rockchip` |

Hôte : `x86_64-linux`. Le tableau présente les environnements de développement ; consultez la [matrice de prise en charge](docs/support.md) pour la validation des SDK propres aux cartes et de la programmation du firmware. ¹ Les logiciels des fabricants doivent être fournis par l’utilisateur ou installés explicitement. L’environnement Nordic n’inclut pas nrfutil / J-Link par défaut.

```bash
nix develop github:ZiYyyun/embedded-toolchains.nix#stm  # Choisissez un environnement dans le tableau
nix run github:ZiYyyun/embedded-toolchains.nix#luatos-cli -- --help
nix build github:ZiYyyun/embedded-toolchains.nix#luatos-utils
nix run github:ZiYyyun/embedded-toolchains.nix#eim
nix run github:ZiYyyun/embedded-toolchains.nix#espressif-ide
```

Paquets individuels : `eim` · `espressif-ide` · `luatool` · `luatos-utils` (mkscriptbin) · `luatos-cli` · `luatools` (Wine) · `riscv64-compat` · `jieli-setup`.

Pour Jieli, lancez `jieli-setup` pour l’initialisation et `jcd` pour changer de répertoire SDK. Pour SEGGER, définissez `SEGGER_JLINK_HOME`, puis lancez `jlink-exe`. Dans un projet ESP, utilisez `esp-configure-vscode` pour configurer l’éditeur.

[Interfaces graphiques Espressif](docs/esp-gui.md) · Documentation détaillée (en chinois) : [plan de réalisation](plan.md) · [prise en charge et validation](docs/support.md) · [référencement dans 3rd-party Flakes](docs/search-index.md) · [provenance](docs/provenance.md) · [analyse des licences](docs/licensing.md).
