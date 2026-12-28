"""Explicitly configure the ESP-IDF extension for the current IDF project."""
import json
import pathlib
import shutil
import sys

cmake = pathlib.Path("CMakeLists.txt")
if not cmake.is_file() or "tools/cmake/project.cmake" not in cmake.read_text():
    sys.exit("Run this command from an ESP-IDF project root.")
settings = pathlib.Path(".vscode/settings.json")
data = json.loads(settings.read_text()) if settings.exists() else {}
if settings.exists():
    backup = settings.with_suffix(".json.bak")
    if backup.exists():
        sys.exit("Backup already exists; move it before running this command again.")
    shutil.copy2(settings, backup)
data.update({"esp-idf.espIdfPath": sys.argv[1], "esp-idf.toolsPath": sys.argv[1] + "/tools", "esp-idf.pythonBin": sys.executable})
if shutil.which("openocd"):
    data["esp-idf.openocdPath"] = shutil.which("openocd")
settings.parent.mkdir(exist_ok=True)
settings.write_text(json.dumps(data, indent=2) + "\n")
print(settings)
