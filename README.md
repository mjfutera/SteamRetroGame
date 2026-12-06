# SteamRetroGame

Retro-style game built in **Godot 4** (GDScript), targeting PC, Steam Deck, and
mobile (Android/Google Play), with full gamepad support (Xbox, PlayStation,
Steam Deck, generic controllers).

## Why Godot + GDScript

- Free, open-source, no runtime/license fees — important for a game you'll
  sell on Steam and Google Play.
- Native export to Windows, Linux (what Steam Deck runs), and Android from the
  same project.
- GDScript avoids the extra .NET/Mono toolchain complexity that C# adds to
  Android and Steam Deck exports.
- Godot's `JOY_BUTTON_*` / `JOY_AXIS_*` constants are normalized across
  controller brands, so one binding table covers Xbox, PlayStation, Steam
  Deck's built-in controller, and generic USB/Bluetooth pads.

## Getting started

1. Install the **Godot 4.x** editor (standard build, not the .NET/Mono build —
   we don't use C#). Available free from godotengine.org, or via Steam
   ("Godot Engine").
2. Open this folder's `project.godot` with the editor.
3. Press **F5** (or the Play button) to run `scenes/main.tscn`.

## Current test playground

`scenes/main.tscn` is a tiny throwaway test level, not the real game: move the
square, collect the 5 yellow coins, avoid the red patrolling enemy (it just
teleports you back to start, no fail state). It exists to prove movement,
gamepad input, collisions, and UI scoring all work end-to-end. Delete or
replace it once the real genre/level design starts.

## Controls (keyboard + gamepad, both work out of the box)

| Action            | Keyboard      | Gamepad              |
|--------------------|---------------|-----------------------|
| Move               | WASD / Arrows | Left stick / D-pad    |
| `action_primary`   | Space / Z     | A (Xbox) / Cross (PS) |
| `action_secondary` | X             | B (Xbox) / Circle (PS)|
| `pause`            | Esc           | Start / Menu button   |

These bindings are registered at runtime by `autoload/input_bootstrap.gd`
rather than hand-written into `project.godot`'s Input Map, so they're
guaranteed valid and easy to re-tune in one place. Feel free to also add them
visually in **Project Settings → Input Map** later if you prefer editing
there — the action names (`move_left`, `move_right`, `action_primary`, ...)
already exist, just with no default events, so the editor won't complain.

## Project structure

```
SteamRetroGame/
├── project.godot          # engine config: 480x270 base res, viewport-stretch
│                           #   scaling (crisp on any PC/phone/Deck aspect
│                           #   ratio), GL Compatibility renderer (runs on
│                           #   old Android devices too)
├── icon.svg                # placeholder project icon — replace with real art
├── autoload/
│   └── input_bootstrap.gd  # registers keyboard + gamepad bindings
└── scenes/
    ├── main.tscn            # entry scene: player + following camera
    └── player/
        ├── player.tscn      # CharacterBody2D placeholder (colored square)
        └── player.gd        # top-down 8-direction movement
```

`player.gd` currently uses free top-down movement
(`CharacterBody2D.MOTION_MODE_FLOATING`). If you land on a platformer instead,
swap it for gravity + jump — ask Claude to do this, or see the
`godot-2d-movement` skill's platformer pattern.

## Next steps

1. **Pick the genre** (platformer / top-down action / shooter / etc.) — this
   decides level structure, camera behavior, and what systems to build next
   (tilemap, enemies, UI, save system...).
2. **Replace placeholder art** — the square/icon are stand-ins. Pixel-art
   sprites can be generated or hand-drawn; ask for help once the genre and
   visual style are set.
3. **Set up exports** (needs the Godot editor UI, so this wasn't done
   automatically):
   - **Windows / Linux (Steam Deck)**: Project → Export → add "Windows
     Desktop" and "Linux/X11" presets. Steam Deck runs the Linux/X11 build
     natively (or the Windows build through Proton); either works, Linux/X11
     is the safer native target. Distribute both through Steamworks
     (requires a Steam Direct app registration at partner.steamgames.com).
   - **Android (Google Play)**: install the Android SDK + a debug/release
     keystore first (Godot's docs walk through this under "Exporting for
     Android"), then add an "Android" export preset, set the package name
     (reverse-domain, e.g. `com.yourstudio.steamretrogame`), enable the
     gamepad/joystick support permission, and export as an `.aab` (Google
     Play requires the Android App Bundle format, not raw `.apk`, for new
     uploads). Upload through the Google Play Console.
   - `export_presets.cfg` is intentionally git-ignored once created, since it
     can contain local keystore paths.
4. **Test on real hardware** — especially a real gamepad and, if possible, an
   actual Steam Deck or Android device, to confirm control scheme and UI
   scaling feel right.
