#!/usr/bin/env bash
# Exercise the bundled JRE and Eclipse installation without opening a workspace.
set -euo pipefail
package=${1:?Usage: test-espressif-ide.sh /nix/store/...-espressif-ide-VERSION}
grep -F "Exec=$package/bin/espressif-ide" "$package/share/applications/espressif-ide.desktop"
test -r "$package/share/pixmaps/espressif-ide.xpm"
test -s "$package/share/licenses/espressif-ide/LICENSE.md"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/home" "$scratch/config" "$scratch/cache" "$scratch/data"
export HOME="$scratch/home" XDG_CONFIG_HOME="$scratch/config"
export XDG_CACHE_HOME="$scratch/cache" XDG_DATA_HOME="$scratch/data"
timeout 90s "$package/bin/espressif-ide" -nosplash \
  -application org.eclipse.equinox.p2.director -listInstalledRoots \
  -data "$scratch/workspace" -vmargs -Xms128m -Xmx768m -XX:ActiveProcessorCount=2 \
  > "$scratch/products.txt" 2>&1 || {
    cat "$scratch/products.txt"
    exit 1
  }
cat "$scratch/products.txt"
grep -q 'com.espressif.idf' "$scratch/products.txt"
