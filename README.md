# Roblox DevKit

## Easy Windows installation (v1.2.1 preview)
Download the ZIP from [Releases](https://github.com/yassermikh/roblox-devkit/releases), extract it and run `Open DevKit Installer.cmd`. Select the local Plugins folder, then Install / Update. For custom launchers, existing candidate folders are listed but not verified; use Browse to select the actual Studio plugin folder. The original command installer remains a standard-folder fallback. PowerShell policy may block downloaded scripts; inspect and unblock the script only if you trust it. Windows and Voidstrap runtime tests are pending.

### Alternative build download
1. Open [GitHub Actions](https://github.com/yassermikh/roblox-devkit/actions) and select the latest successful Build plugin run.
2. Download the `DevKit-Windows` artifact (GitHub sign-in may be required), then extract the entire ZIP.
3. Close Studio and double-click `Install DevKit.cmd`.
4. Open Studio and find DevKit under Plugins.

No administrator access or Rojo required. The installer copies the bundled model into the standard local Roblox Plugins directory, verifies the copy, and retains a backup when replacing an existing installation. Custom Studio installations may need manual installation. Windows runtime validation pending.

An early-stage Roblox Studio plugin for diagnostics, asset reference editing and recovery tools.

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
Initial implementation, not yet tested in Studio. Asset editing is implemented but runtime validation is pending. Automatic cleanup is not implemented. Session snapshots and native backup guidance are available.

See [manual testing instructions](docs/testing.md). Contributions and reproducible bug reports are welcome. Never include private game source or credentials.

## Session snapshots (v0.2.0 development)
Open Snapshots from the toolbar. Capture up to 20 selected Workspace objects, excluding script-containing or non-archivable trees. Capture replaces the previous snapshot only when at least one object is captured. Restore creates copies in Workspace with undo recording; originals are unchanged. Snapshots are memory-only and disappear on plugin unload or Studio exit. External references may still point to original objects. This is not a persistent project backup.

Additional script checks are textual heuristics, not a parser; comments and strings can trigger false positives.

## Asset browser (v0.3.0 development)
Open Assets from the toolbar and refresh to group asset references by exact content ID. Click a row to select its referencing instances. Up to 300 groups are displayed. No asset uploads or modifications occur.

## Automated builds
The GitHub Actions Build plugin workflow checks repository structure and builds RobloxDevKit.rbxm using Rojo. Download the artifact from a successful run. Build success does not establish Studio runtime compatibility.

## Persistent backups
See [backup guidance](docs/backups.md). Automatic persistent backups are not implemented.

## v0.4.0 development
Asset editor: select trees, enter old/new numeric IDs, preview, then apply. Supports sounds, decals, textures, animations and GUI images; exact rbxassetid:// matches only. Undo supported. Mesh replacement is excluded.
Source backup: explicitly capture selected scripts into local plugin settings, keyed by nonzero place ID. Up to 30 scripts and 100 KB total source; previous capture is replaced. Recover into ModuleScripts in ServerStorage. This is not automatic or a full project backup; local settings can be lost. Runtime validation pending.

## Reliability notes
New source backups use hex-encoded JSON and verify settings read-back. This is not encryption. Do not store secrets in scripts. Editing and recovery are blocked during playtesting. Runtime tests remain pending.

## v1.0.0-rc.1 (development candidate)
Adds categorized diagnostics, advisory security rules, global name/source/tag search, local heartbeat and memory metrics, previewable numbered renaming and shadow optimization, literal numeric require reports, previous source backup recovery, copyable audit reports and central navigation. All new Studio behavior requires runtime testing. This is not a stable release. Full automatic backups, graphical dependencies, comprehensive optimization, themes and keyboard shortcuts remain future work.
