# Environment Audit

Date: 2026-12-12. Taken before anything was installed.

## System

| Item | Value |
|---|---|
| OS | Windows 10 Pro 10.0.19045, 64-bit |
| Project directory | `C:\Users\Lenovo\Documents\langit-yang-terlupakan` |
| Free space on C: | 22.5 GB |

## Dependencies

| Dependency | Status | Detail |
|---|---|---|
| Node.js | INSTALLED | v24.21.0 |
| npm / npx | INSTALLED | 11.19.0 |
| Python | INSTALLED | 3.12.10 on PATH; 3.13 available through `py` |
| uv / uvx | INSTALLED | 0.12.16, the copy bundled with Hermes (`%LOCALAPPDATA%\hermes\bin`). Removing Hermes would also remove it |
| Git | INSTALLED | 2.55.0.windows.5; global identity is set (not changed) |
| Godot | INSTALLED | 4.8.stable.official.6b1d9928d at `C:\Godot_v4.8-stable_win64.exe\` (the folder name ends in `.exe`). Not on PATH |
| Godot export templates | MISSING | Only needed to export a Windows build |
| Aseprite | MISSING | Not found on PATH, in the registry, Steam, or user folders |
| Claude Code | INSTALLED | 2.1.334 |
| Godot AI plugin and MCP server | MISSING | See `GODOT_MCP_SETUP.md` |
| Gamedev Agent Skills | MISSING | See `AGENT_SKILLS.md` |

## Existing Claude Code MCP servers

These were present before setup and are left untouched.

| Server | State at audit |
|---|---|
| claude.ai Claude Docs | connected |
| claude.ai Canva | connected |
| antislop-contrast (plugin) | connected |
| codebase-memory-mcp | connected in `claude mcp list`, timed out once in the desktop session |
| figcraft | failed to connect |

## Existing project files

A new, empty Godot 4.8 project (`Compatibility` renderer), with no scenes or scripts:
`project.godot`, `icon.svg`, `icon.svg.import`, `.editorconfig`, `.gitattributes`, `.gitignore`, `.godot/`.

It is not a Git repository. The Godot editor had it open during the audit, with unsaved changes.
