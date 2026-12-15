#!/usr/bin/env bash
set -euo pipefail
python3 scripts/check.py
# Avoid special init-file handling and use an explicit ordinary script mapping.
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
cp src/init.server.luau "$stage/DevKit.server.lua"
printf '%s\n' '{"name":"RobloxDevKit","tree":{"$path":"DevKit.server.lua"}}' > "$stage/default.project.json"
rojo build "$stage/default.project.json" -o RobloxDevKit.rbxmx
python3 - <<'PY'
from pathlib import Path
import xml.etree.ElementTree as ET
root = ET.parse("RobloxDevKit.rbxmx").getroot()
scripts = root.findall(".//Item[@class='Script']")
assert len(scripts) == 1, "Expected one Script"
props = scripts[0].find("Properties")
assert props is not None
source = next((p for p in props if p.get("name") == "Source"), None)
assert source is not None and source.text, f"Missing embedded source; property names: {[p.get('name') for p in props]}"
expected = Path("src/init.server.luau").read_text()
assert source.text.rstrip() == expected.rstrip(), "Source mismatch"
print(f"Verified full embedded source: {len(source.text)} characters ({source.tag}).")
PY
rojo build "$stage/default.project.json" -o RobloxDevKit.rbxm
test "$(wc -c < RobloxDevKit.rbxm)" -gt 1024
cp src/init.server.luau RobloxDevKit.lua
cmp src/init.server.luau RobloxDevKit.lua
