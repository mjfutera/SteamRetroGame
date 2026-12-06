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
3. Press **F5** (or the Play button). You land on the main menu — click
   **Graj** to drop into the maze.

## Current test playgrounds

Two throwaway test levels so far — neither is the real game, both exist to
prove systems work end-to-end before the real genre/level design starts:

- **`scenes/maze/maze_main.tscn`** (reached via the main menu's "Graj"
  button) — a first-person 3D maze, regenerated with a different layout
  every run. Walk to the glowing yellow sphere to "win". Built entirely from
  code at runtime (see `maze_generator.gd` for the recursive-backtracker
  algorithm and `maze_main.gd` for how it turns that into walls/floor/goal).
  Has an **Ustawienia** (Settings) button top-right with a virtual-pad
  toggle (see below).
- **`scenes/main.tscn`** — the original 2D top-down test: collect 5 coins,
  avoid a patrolling enemy. Open it directly and hit **F6** (Run Current
  Scene) instead of F5 — it isn't wired into the menu.

## Menu, settings, and the virtual pad

`scenes/ui/main_menu.tscn` is now the project's main scene: a title and a
**Graj** button that loads the maze. In the maze, the **Ustawienia** button
(top-right) opens a small panel with a **Wirtualny pad** checkbox:

- **Off** (default on desktop): keyboard, mouse, and any connected gamepad
  control the game, same as before.
- **On** (default automatically on Android/iOS, via `OS.has_feature("mobile")`
  in `autoload/settings.gd`): two on-screen analog sticks appear
  (`scenes/ui/virtual_pad.tscn`) — left for movement, right for look. They
  work with touch *and* mouse drag, so you can test them on PC too, even
  though they're meant for phones.

The setting is saved to `user://settings.cfg` (via `ConfigFile`), so it
persists between runs. The virtual sticks don't talk to the player script
directly — `virtual_joystick.gd` drives the same `move_*`/`look_*` InputMap
actions everything else uses, via `Input.action_press()`/`action_release()`,
so the player controller has no idea whether input came from a stick, a pad,
or a finger.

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
│   ├── game.gd             # score/signals for the 2D coin test
│   └── settings.gd         # virtual-pad toggle, saved to user://settings.cfg
└── scenes/
    ├── main.tscn            # 2D test: player + following camera
    ├── player/              # 2D top-down placeholder (colored square)
    ├── coin/, enemy/, ui/   # 2D test's coins, patrol enemy, HUD
    ├── maze/                # 3D test: procedural maze
    │   ├── maze_main.tscn   #   maze scene (loaded from the menu)
    │   ├── maze_main.gd     #   builds walls/floor/goal/HUD at runtime
    │   └── maze_generator.gd#   recursive-backtracker maze algorithm
    ├── player3d/
    │   ├── player_fp.tscn   #   first-person CharacterBody3D
    │   └── player_fp.gd     #   mouse + gamepad look, WASD move, jump
    └── ui/
        ├── main_menu.tscn   #   current main scene: title + "Graj"
        ├── settings_panel.tscn/.gd  # virtual-pad toggle popup
        ├── virtual_pad.tscn #   two on-screen sticks (move + look)
        └── virtual_joystick.tscn/.gd # single stick: touch+mouse -> actions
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
