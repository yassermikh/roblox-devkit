# Roblox DevKit

An early-stage Roblox Studio plugin for read-only project diagnostics.

## Current features
- Dockable diagnostics panel.
- Instance, part, script and particle emitter counts.
- Heuristic warnings for high particle rates and unbounded loop patterns.
- Select flagged objects directly in Studio.

Warnings are suggestions, not measured performance results or complete static analysis. Source access depends on Studio permissions. Findings are capped at 200.

- Searchable findings and total warning counts.
- Complex mesh collision, invisible shadow caster and long-range shadow light hints.
- Asset reference inventory for sounds, textures, meshes and animations.
- Empty folder detection and unreadable script counts.

Asset reuse is informational, not evidence of waste. Empty folders may be intentional. No automatic deletion is performed.

## Development installation
Install Rojo, clone this repository and run `rojo build -o RobloxDevKit.rbxm` in the repository root. Insert the model into a disposable Studio place and save the script as a local plugin using the context menu. Remove the inserted script from the place afterward. Open DevKit from the Plugins toolbar.

## Status
Initial implementation, not yet tested in Studio. Asset editing, automatic cleanup and backups are planned; inventory and cleanup hints are implemented.

See [manual testing instructions](docs/testing.md). Contributions and reproducible bug reports are welcome. Never include private game source or credentials.

## Session snapshots (v0.2.0 development)
Open Snapshots from the toolbar. Capture up to 20 selected Workspace objects, excluding script-containing or non-archivable trees. Capture replaces the previous snapshot only when at least one object is captured. Restore creates copies in Workspace with undo recording; originals are unchanged. Snapshots are memory-only and disappear on plugin unload or Studio exit. External references may still point to original objects. This is not a persistent project backup.

Additional script checks are textual heuristics, not a parser; comments and strings can trigger false positives.
