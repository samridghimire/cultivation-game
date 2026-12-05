# Assets

Placeholder art is drawn in code (`_draw()`) until each sprite is mapped. Sprites are mapped in `data/sprites.json`
(GFX-001); packs live in `assets/third_party/<pack>/` with their license file, and CC-BY authors appear on the credits screen.

| file | pack | author | license | url |
|---|---|---|---|---|
| `assets/third_party/ninja_adventure/**` | Ninja Adventure Asset Pack (whole art set: Actor, Backgrounds, FX, Items, Ui incl. font; mapped by GFX-002..005) | Pixel-boy & AAA | CC0 1.0 (`LICENSE.txt` in the folder) | https://pixel-boy.itch.io/ninja-adventure-asset-pack |

- **Sound effects:** procedural, synthesized in code at startup by `src/autoload/audio.gd` (sine/noise envelopes). No audio files.
- **Ambient music:** procedural too (`Audio.synth_music`): a seeded pentatonic pluck loop plus drone per mood (calm / normal / dark), on the Music bus.
- **Engine:** Godot Engine (MIT), see `Engine.get_license_text()`.
