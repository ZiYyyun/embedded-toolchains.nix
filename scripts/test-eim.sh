#!/usr/bin/env bash
# Run outside the Nix build sandbox: bubblewrap needs user namespaces.
set -euo pipefail

package=${1:?Usage: test-eim.sh /nix/store/...-eim-VERSION}
test -s "$package/share/licenses/eim/LICENSE"
grep -F "Exec=$package/bin/eim" "$package/share/applications/eim.desktop"
test -x "$package/bin/eim-shell"

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/home" "$scratch/config" "$scratch/cache" "$scratch/data"
export HOME="$scratch/home" XDG_CONFIG_HOME="$scratch/config"
export XDG_CACHE_HOME="$scratch/cache" XDG_DATA_HOME="$scratch/data"

"$package/bin/eim" --help > "$scratch/help.txt"
grep -q 'gui' "$scratch/help.txt"
"$package/bin/eim" --version
"$package/bin/eim" list

"$package/bin/eim-shell" -euc '
  cd "$1"
  python3 -c "import ssl, ctypes, sqlite3, venv, pip; print(ssl.OPENSSL_VERSION)"
  python3 -m venv probe
  probe/bin/python3 -m pip --version
  probe/bin/python3 -c "import ssl, ctypes; assert ctypes.CDLL(\"libusb-1.0.so.0\")"
  for tool in git wget flex bison gperf ccache cmake ninja make gcc dfu-util; do
    command -v "$tool"
  done
  # Model the FHS interpreter used by downloaded vendor executables.
  echo "int main(void) { return 0; }" > probe.c
  gcc probe.c -Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2 -o probe-bin
  ./probe-bin
' eim-test "$scratch"
