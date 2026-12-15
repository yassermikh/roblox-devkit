# Roblox DevKit 1.3

One button. One docked workspace. A local Roblox Studio toolkit under the MIT license.

## Install or upgrade (Windows / Voidstrap)

Download `RobloxDevKit.lua` from [Releases](https://github.com/yassermikh/roblox-devkit/releases).
Close Studio, open `%LOCALAPPDATA%\Roblox\Plugins`, remove the previous `RobloxDevKit.rbxm` or replace the previous `RobloxDevKit.lua`, and install **only one** of the new plugin files. Leave other plugins untouched. Restart Studio, open Plugins, and click DevKit.

Alternatively extract the Windows ZIP and use its graphical installer. Remove any older DevKit Lua copy before using the RBXM installer. Custom launchers may require selecting the actual Plugins folder.

## Workspace

Dashboard, diagnostics, asset browser and editor, global search and local metrics, organization tools, session and script-source backups, literal dependency reports, audit reports and safety information. All tools live in the same dock window. The toolbar uses a temporary Roblox documentation example icon; the workspace has its own DK mark.

## Safety and validation

Diagnostics and security checks are heuristic. Asset replacement and organization changes require previews and use Studio undo. Local source backups require a published place ID and do not replace full game backups. Runtime testing of the redesign is pending; use a disposable place first. Older builds are superseded due to packaging defects and toolbar clutter; not every old feature was independently tested.

## Development

Install Rojo 7.4.4 and run `bash scripts/build.sh` on a compatible shell. CI validates the source embedded in an XML model, binary model size, and the single-toolbar/single-widget structure. These checks are not runtime tests. See [manual tests](docs/testing.md) and [backup guidance](docs/backups.md).
