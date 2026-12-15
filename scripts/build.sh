#!/usr/bin/env bash
set -euo pipefail
python3 scripts/check.py
tmp=src/init.server.lua
test ! -e "$tmp"
mv src/init.server.luau "$tmp"
trap 'mv "$tmp" src/init.server.luau' EXIT
rojo build -o RobloxDevKit.rbxmx
python3 - <<'PY'
from pathlib import Path
import xml.etree.ElementTree as ET
root = ET.parse("RobloxDevKit.rbxmx").getroot()
scripts = root.findall(".//Item[@class='Script']")
assert len(scripts) == 1, "Expected one Script"
source = scripts[0].find("./Properties/ProtectedString[@name='Source']")
assert source is not None and source.text, "Missing embedded source"
assert source.text.rstrip() == Path("src/init.server.lua").read_text().rstrip(), "Source mismatch"
print("Verified complete embedded source in XML build.")
PY
rojo build -o RobloxDevKit.rbxm
test "$(wc -c < RobloxDevKit.rbxm)" -gt 1024
cp "$tmp" RobloxDevKit.lua
