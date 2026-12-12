# Godot AI MCP Setup

Source: https://github.com/hi-godot/godot-ai (MIT), release v4.5.3, set up 2026-12-12.

## Requirements (from the upstream docs)

Godot 4.7+ (here 4.8), uv (here 0.12.16), Python 3.11 to 3.14, an MCP client.

## What was installed

1. `godot-ai-v4-plugin.zip` from the v4.5.3 release, SHA-256
   `dd402f16f0647fd41799a5932cd1979c4e9a399542d3847aac406c5f0aac648e` (matches GitHub's digest),
   extracted to `addons/godot_ai/`.
2. Plugin enabled in `project.godot`. It adds the `_mcp_game_helper` autoload.
3. `.mcp.json` (project scope) with a `godot-ai` stdio server. The command came from the
   plugin's own launcher function with default ports 8000 (server) and 9500 (editor) and
   telemetry off. Other MCP servers were not touched.
4. `%LOCALAPPDATA%\godot-ai` created from a normal terminal (see "Claude desktop app" below).

`.mcp.json` holds absolute paths for this machine. Do not share it as it is.

## Verification (2026-12-12)

A test MCP client ran the exact `.mcp.json` command against the open editor:

| Check | Result |
|---|---|
| Server initialises | yes |
| Tools listed | 47 |
| `editor_state` (project, Godot version, open scene) | correct |
| `scene_get_hierarchy` on `main.tscn` | returned the live tree |
| `project_run`, game helper, `project_manage(stop)` | game ran and stopped |
| `logs_read` | no errors; one video driver warning |

**Not yet verified:** Claude Code itself using the tools. `claude mcp get godot-ai` reports
"Pending approval" until you approve the project server.

## To finish

1. Open the project with Godot 4.8 and keep the editor open.
2. Start a new Claude Code session in this folder (or run `claude` in a terminal here) and
   approve `godot-ai` when asked.
3. Check with `/mcp` or `claude mcp get godot-ai`, then ask Claude to show the scene tree.
4. In Godot: **Editor > Editor Settings > Plugins > godot_ai**: turn `telemetry_enabled` off
   and set `mcp_client_scope` to `project`. Otherwise the dock may report the entry as
   mismatched, and its **Configure** button writes a user-wide entry.

## Tools

47 tools in groups: session and editor (`editor_state`, `logs_read`, `editor_screenshot`),
scenes and nodes (`scene_*`, `node_*`), scripts (`script_*`), running and testing
(`project_run`, `game_manage`, `test_run`), signals, input map, UI, animation, camera, audio,
tilemap and more. Full list: upstream `docs/TOOLS.md`.

## Limitations

- The editor must be open. The plugin is disabled in headless runs.
- The plugin will not write `project.godot` directly, `override.cfg` or `.godot/`.
- Windows gives no isolation of the server from other local accounts.
- The server can edit and run the project. Review changes it makes; there is no Git history yet.

## Claude desktop app (Windows)

The desktop app is a packaged (MSIX) app. If a server it starts is the first to create
`%LOCALAPPDATA%\godot-ai`, the folder lands in the app's private storage and Godot reports
"Port 8000 held by another process". The folder now exists in the normal location. If that
message ever appears, follow "Windows: a packaged AI client hides the record" in the upstream
`docs/port-conflicts.md`.

## Troubleshooting

| Symptom | Try |
|---|---|
| Dock shows disconnected | **Reload Plugin** in the dock, or restart Godot |
| Port 8000 or 9500 in use | `Get-NetTCPConnection -State Listen -LocalPort 8000` |
| `uvx` not found | It is the Hermes copy. If Hermes was removed, install uv and redo `.mcp.json` |
| Updating the plugin | Use **Update** in the dock. Do not unzip over `addons/godot_ai/` |

To remove: disable the plugin, delete `addons/godot_ai/`, run
`claude mcp remove godot-ai -s project`.
