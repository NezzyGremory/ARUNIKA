# Agent Skills

Source: https://github.com/gamedev-skills/awesome-gamedev-agent-skills (Apache-2.0),
commit `38c4a02`, installed 2026-12-12.

The repository holds 79 skills plus a `router` skill that picks among them. It documents two
install routes (Skills CLI and Claude Code plugins). This project uses the Skills CLI, at
project scope, with copied files (no symlinks, which are unreliable on Windows).

```powershell
npx skills add gamedev-skills/awesome-gamedev-agent-skills --skill router --skill godot-gdscript <...> -a claude-code --copy -y
```

Location: `.claude/skills/<name>/SKILL.md`. Lock file: `skills-lock.json`.

## Installed (20)

| Skill | Use it for |
|---|---|
| `router` | Choosing skills when the right one is unclear |
| `godot-gdscript` | Typed GDScript, parse errors |
| `godot-nodes-scenes` | Scene structure, instancing, broken `res://` paths |
| `godot-signals-groups` | Signals and groups |
| `godot-2d-movement` | `CharacterBody2D` movement |
| `godot-tilemap` | `TileMapLayer` and `TileSet` (16x16 tiles) |
| `godot-physics` | Collision layers, `Area2D` |
| `godot-animation` | `AnimatedSprite2D`, animation state |
| `godot-ui-control` | `Control` nodes, dialogue boxes |
| `godot-resources` | Data as `Resource` / `.tres` |
| `godot-audio` | Godot audio API |
| `godot-gdscript-headless-testing` | Tests with `godot --headless` |
| `platformer` | Jump feel |
| `create-game-assets` | Art consistency and QA |
| `input-systems` | Input actions, rebinding |
| `camera-systems` | Follow camera |
| `level-design` | Room layout from player metrics |
| `game-ui-ux` | Menu and HUD rules |
| `audio-design` | Mixing and ambience |
| `dialogue-systems` | Branching dialogue (later milestone) |

Not installed: other engines, multiplayer, 3D, C#, shipping workflows and unrelated genres.
`godot-export` is worth adding when a Windows build is wanted.

## How Claude should use them

1. Load the one to three skills that match the task, engine skill first.
2. If `router` points to a skill that is not installed, say so instead of guessing its content.
3. The skills target Godot 4.7; this project is on 4.8. Check 4.8 behaviour when they disagree.
4. Some skills ship helper scripts (Python or GDScript). Read a script before running it.
5. `CLAUDE.md` and the user's instructions override skill advice.

## Maintenance and recovery

```powershell
npx skills list
```

To update, run `npx skills update`. If a skill folder is damaged, delete only that folder under
`.claude/skills/` and rerun the `add` command with `--skill <name>`. The CLI needs Node.js 22.20
or later.
