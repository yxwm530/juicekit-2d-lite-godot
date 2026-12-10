# JuiceKit 2D Lite — Stack-Safe Hitstop & Trauma Camera Shake for Godot 4

Drop-in **stack-safe Hitstop freeze frames** and **trauma-based `JuiceCamera2D` shake** for **Godot 4.3 – 4.6+** (Compatibility / WebGL2, Forward+, Mobile).

100% pure, strictly typed GDScript — zero external assets, zero dependencies, MIT licensed.

![JuiceKit 2D Lite Preview](media/preview_lite.png)

## Features
- **Stack-Safe Hitstop (`Juice.hitstop`)**: Driven by unscaled wall-clock `Time.get_ticks_usec()` so rapid multi-hits never freeze or corrupt `Engine.time_scale`.
- **Trauma-Squared `JuiceCamera2D`**: Smooth `FastNoiseLite` shake + directional recoil kick + impact punch-zoom + subtle micro-roll. Auto-registers with `Juice` on `_ready()` (also works cleanly with plain `Camera2D`).
- **Accessibility Ready**: Wire `Juice.set_enabled(bool)` and `Juice.set_intensity(float)` directly into your game's Reduced Motion / Screen Shake slider.
- **Cross-Renderer Parity**: Verified on Godot 4.3+ across Compatibility (WebGL2/HTML5), Forward+, and Mobile.

## 2-Step Quick Start
1. Install via the **Godot AssetLib** (or copy `addons/juicekit_2d_lite/` into your project's `addons/` folder) and enable **JuiceKit 2D Lite** in *Project Settings -> Plugins* (automatically registers the `Juice` autoload).
2. Add a **`JuiceCamera2D`** node to your scene (or keep your existing `Camera2D`), then call from anywhere:

```gdscript
# Crisp 70ms hitstop freeze frame (spam-safe on rapid hits)
Juice.hitstop(0.07, 0.05)

# Trauma-squared directional camera kick + punch zoom
Juice.shake(0.6, Vector2.RIGHT)

# Accessibility / Options menu hooks
Juice.set_intensity(0.5)   # 50% strength
Juice.set_enabled(false)   # Disable cleanly & restore defaults
```

---

## Need Full Combat + UI Game Feel & Shaders? (JuiceKit 2D Full Suite)

If you want to upgrade from Hitstop & Camera Shake to a complete 100% procedural **2D Combat + UI Game Feel & VFX Suite** (sharing the exact same `Juice` API), try the live **2-Tab HTML5 Browser Playground** on itch.io:

- **Play the Live Browser Demo & Full Suite on itch.io:** https://yxwm530.itch.io/juicekit-2d-godot4
- **Free Lite itch.io Mirror:** https://yxwm530.itch.io/juicekit-2d-lite-godot4

| Capability | JuiceKit 2D Lite (MIT Free) | JuiceKit 2D Full Suite (itch.io) |
| :--- | :---: | :---: |
| Stack-Safe Hitstop (`Juice.hitstop`) | Included | Included |
| `JuiceCamera2D` (Trauma + Directional Kick + Punch Zoom) | Included | Included |
| Global `Juice.enabled` & `Juice.intensity` Controls | Included | Included |
| True 1-Line `Juice.hit(...)` + Zero-Code `JuiceFeedback2D` Node | — | Full Suite |
| Anime Impact Frames (`bw_invert`, `manga_lines`, `gold_flash`) | — | Full Suite |
| True Screen-Space Refraction Shockwaves (HUD-safe `layer = 5`) | — | Full Suite |
| Procedural Ember Dissolve Death Shader + Slow-Mo Ramps | — | Full Suite |
| `JuiceTrail2D` (WebGL2-Safe 2D Tapered Sword/Projectile Ribbon) | — | Full Suite |
| UI & HUD Juice (`JuiceHealthBar`, `JuiceButton`, `punch_ui`, `shake_ui`) | — | Full Suite |
| Hit Flash, Spring Squash, Slash Arcs, Sparks, Ghost Trails, Damage Popups | — | Full Suite |
| 10 Multi-Genre `.tres` Presets + 9 Synthesized PCM SFX | — | Full Suite |

## License
MIT License — see [LICENSE](LICENSE).
