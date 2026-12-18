# Supernatural VFX prototype

## Status

This is an isolated Godot 4.8 prototype, not wired into the campaign or the main player scene.

- `scripts/vfx/supernatural_aura.gd` builds a reusable, opt-in aura with a pixel-grid canvas shader and a small GPUParticles2D emitter.
- `shaders/lighting/supernatural_aura.gdshader` draws the animated halo, arcs, and motes.
- `scenes/dev/supernatural_vfx_preview.tscn` previews the effect on Raka and an explicitly uncharacterized crimson VFX anchor labelled for Murkala.
- Call `set_active(true)` / `set_active(false)` from a future ability or cinematic to control an attached aura. It remains disabled by default.

## Palette roles

- Raka: golden orange, amber, and cream highlights.
- Murkala: crimson, dark red, and pink-red highlights. This is only the effect palette; the project currently has no Murkala character asset or animation to attach it to.

## Animation audit

Raka already uses `AnimatedSprite2D` and `SpriteFrames` with 48x64 atlas regions. The current `player_visuals.gd` carries stride progress across walk/run transitions and snaps presentation to the pixel grid to reduce jitter. The prototype follows the existing animation and boosts aura/particle motion slightly for run/jump/fall; it does not replace the locomotion system with an AnimationTree because the project has no AnimationPlayer clips for the sprite-sheet states.

## Asset research and provenance

- Local project search found no pre-existing Marakala/Murkala character art or supernatural VFX pack.
- PixelFX URLs supplied by the user could not be checked online in this session; no claims are made about their current catalog or terms.
- No external or paid assets were downloaded or used. The aura is procedural GDScript/shader code authored for this prototype; the only character art displayed is the project's existing Raka sprite sheet.
- Do not treat the crimson anchor as a final Murkala design. Attach the reusable crimson palette to Murkala only after the approved character asset/scene exists.
