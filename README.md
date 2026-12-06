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
3. Press **F5** (or the Play button) to run the current main scene
   (`scenes/maze/maze_main.tscn`).

## Current test playgrounds

Two throwaway test levels so far — neither is the real game, both exist to
prove systems work end-to-end before the real genre/level design starts:

- **`scenes/maze/maze_main.tscn`** (current main scene) — a first-person 3D
  maze, regenerated with a different layout every run. Walk to the glowing
  yellow sphere to "win". Built entirely from code at runtime (see
  `maze_generator.gd` for the recursive-backtracker algorithm and
  `maze_main.gd` for how it turns that into walls/floor/goal).
- **`scenes/main.tscn`** — the original 2D top-down test: collect 5 coins,
  avoid a patrolling enemy. Switch back to it via Project Settings → General
  → Application → Run → Main Scene, or just open it and hit **F6** (Run
  Current Scene) instead of F5.

## Controls (keyboard + gamepad, both work out of the box)

| Action              | Keyboard          | Gamepad                 |
|---------------------|-------------------|--------------------------|
| Move                | WASD / Arrows     | Left stick / D-pad      |
| Look (3D only)      | Mouse             | Right stick             |
| `action_primary`    | Space / Z         | A (Xbox) / Cross (PS)   |
| `action_secondary`  | X                 | B (Xbox) / Circle (PS)  |
| `pause`             | Esc               | Start / Menu button     |

In the 3D maze, `action_primary` jumps, and `pause` (Esc/Start) toggles mouse
capture so you can get your cursor back without closing the window.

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
│   ├── input_bootstrap.gd  # registers keyboard + gamepad bindings
│   └── game.gd             # score/signals for the 2D coin test
└── scenes/
    ├── main.tscn            # 2D test: player + following camera
    ├── player/              # 2D top-down placeholder (colored square)
    ├── coin/, enemy/, ui/   # 2D test's coins, patrol enemy, HUD
    ├── maze/                # 3D test: procedural maze
    │   ├── maze_main.tscn   #   current main scene
    │   ├── maze_main.gd     #   builds walls/floor/goal/HUD at runtime
    │   └── maze_generator.gd#   recursive-backtracker maze algorithm
    └── player3d/
        ├── player_fp.tscn   #   first-person CharacterBody3D
        └── player_fp.gd     #   mouse + gamepad look, WASD move, jump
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
