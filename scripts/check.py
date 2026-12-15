import json
from pathlib import Path
root = Path(__file__).resolve().parents[1]
project = json.loads((root / "default.project.json").read_text())
source = root / project["tree"]["$path"]
if source.is_dir():
    source = source / "init.server.luau"
assert source.is_file(), "Missing plugin entrypoint"
assert source.read_text().strip(), "Empty plugin"
for path in ("README.md", "docs/testing.md"):
    assert (root / path).is_file(), path
print("Repository structure checks passed (not Studio runtime tests).")
src = source.read_text()
assert src.count("toolbar:CreateButton(") == 1, "Expected exactly one toolbar button"
assert src.count("plugin:CreateDockWidgetPluginGuiAsync(") == 1, "Expected exactly one dock widget"
assert "v1.3.0" in src
print("Single-window structure checks passed.")
