# Godot Official Asset Library Submission Guide (JuiceKit 2D Lite)

Follow these 2 steps (~5 minutes total) to publish **JuiceKit 2D Lite** inside the Godot 4 Editor's built-in **AssetLib** (your strongest free evergreen funnel to https://yxwm530.itch.io/juicekit-2d-godot4).

---

## Step 1: Push This Folder to a Public GitHub Repository

1. Create a **Public** empty repository on GitHub (https://github.com/new):
   - Repository name: `juicekit-2d-lite-godot`
   - Do **NOT** initialize with README or License (this folder already has them + `v1.0.0` tag).
2. Open PowerShell inside `C:\Users\yxwm\.gemini\antigravity\scratch\juicekit-2d-lite-assetlib` and run (replace `YOUR_GITHUB_USER` with your GitHub username):
```powershell
git remote add origin https://github.com/YOUR_GITHUB_USER/juicekit-2d-lite-godot.git
git push -u origin main --tags
```
3. *(Recommended)* On GitHub -> **Releases** -> **Draft a new release** -> pick existing tag `v1.0.0` -> Title `JuiceKit 2D Lite v1.0.0` -> click **Publish release**.

---

## Step 2: Submit on Godot Official Asset Library

Open https://godotengine.org/asset-library/asset/submit (log in or register) and fill EVERY field exactly as below (replace `YOUR_GITHUB_USER`):

| Form Field | Exact Value to Enter |
| :--- | :--- |
| **Asset Name** | `JuiceKit 2D Lite — Hitstop & Camera Shake` |
| **Category** | `2D Tools` |
| **Godot Version** | `4.3` *(Godot AssetLib automatically shows 4.3 plugins to 4.3, 4.4, 4.5, and 4.6+ users!)* |
| **Version String** | `1.0.0` |
| **License** | `MIT` |
| **Repository Host** | `GitHub` |
| **Repository URL** | `https://github.com/YOUR_GITHUB_USER/juicekit-2d-lite-godot` |
| **Issues URL** | `https://github.com/YOUR_GITHUB_USER/juicekit-2d-lite-godot/issues` |
| **Download Commit / Tag** | `v1.0.0` |
| **Icon URL** | `https://raw.githubusercontent.com/YOUR_GITHUB_USER/juicekit-2d-lite-godot/main/icon.png` |

### Description (Copy-Paste Ready — Clean, Honest & Review-Safe)
```text
Drop-in stack-safe Hitstop freeze frames and trauma-based Camera2D shake for Godot 4.3+ (Compatibility/WebGL2, Forward+, Mobile).

100% pure strictly typed GDScript with zero external assets or dependencies:
- Stack-safe Juice.hitstop(duration, time_scale) using unscaled wall-clock timers so rapid multi-hits never freeze or corrupt Engine.time_scale.
- Trauma-squared JuiceCamera2D with smooth FastNoiseLite shake, directional recoil kick, impact punch-zoom, and micro-roll (auto-registers with Juice autoload).
- Built-in accessibility hooks: Juice.set_enabled(bool) and Juice.set_intensity(float).

Quick Start:
1. Enable "JuiceKit 2D Lite" in Project Settings -> Plugins (registers the Juice autoload).
2. Add a JuiceCamera2D node (or keep your existing Camera2D) and call Juice.hitstop(0.07) or Juice.shake(0.6, Vector2.RIGHT).

Looking for Anime Impact Frames, Screen-Space Refraction Shockwaves, Ember Dissolve Death, 2D Sword Ribbon Trails, UI/HUD Juice (JuiceHealthBar, JuiceButton), zero-code JuiceFeedback2D, 10 presets & 9 synthesized SFX? Try the live HTML5 browser playground for JuiceKit 2D Full Suite on itch.io: https://yxwm530.itch.io/juicekit-2d-godot4
```

### Previews (Add 2 Image Previews)
1. **Type:** `Image` · **Image URL:** `https://raw.githubusercontent.com/YOUR_GITHUB_USER/juicekit-2d-lite-godot/main/media/preview_lite.png`
2. **Type:** `Image` · **Image URL:** `https://raw.githubusercontent.com/YOUR_GITHUB_USER/juicekit-2d-lite-godot/main/media/preview_full_suite.png`

Click **Submit**! Godot moderators typically approve clean MIT addons with proper `.gitattributes` and `addons/` layout within **1 to 3 days**.
