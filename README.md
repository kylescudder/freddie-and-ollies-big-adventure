<img src="assets/icon.svg" width="64" height="64" alt="">

# Freddie & Ollie’s Big Adventure

A **native Godot 4 game written in GDScript**. Two players explore an illustrated isometric room as a white, blue-eyed cat (Freddie) and a black, green-eyed cat (Ollie). The name assignments are provisional.

The playable sample room has a cooperative switch puzzle, a collectible key, and a shared exit. Cats boop after five seconds idle nearby, then take turns grooming each other. Moving either cat interrupts affection. Godot handles character movement, collision bodies, switch areas, native UI, input and rendering; no browser, React or Bun is needed to run this version.

## Play

Tested with **Godot 4.7.2** on macOS.

- **Mac:** double-click `Play.command`, or run `./Play.command` in a terminal. The launcher requires Godot installed on PATH or at `/Applications/Godot.app`.
- **Godot editor:** import `project.godot` and press **F5**.
- **Terminal:** run `godot --path .` from this directory.

| Cat | Keyboard movement | Interact | Controller |
| --- | --- | --- | --- |
| Freddie | W A S D | E | Device 0: left stick / D-pad, A |
| Ollie | Arrow keys | / | Device 1: left stick / D-pad, A |

Players share a keyboard or use two controllers; keyboard and controller input can coexist. **Escape** or controller **Start** pauses/resumes, **R** restarts, **H** toggles a hint, and **F1** opens help. Losing window focus pauses gameplay. The HUD also has native pause, restart and help buttons. Keyboard rollover depends on the keyboard hardware. Physical controllers have not yet been tested.

This is a desktop project, not a standalone exported `.app`: use the installed Godot engine to play. The launcher imports resources automatically on its first run. Export templates are not installed on this machine. Mobile touch controls and a mobile export are not part of this port.

## Source

- `project.godot` — main project, viewport and renderer settings.
- `game/scenes/main.tscn` — native game scene.
- `game/scenes/cat.tscn` — reusable `CharacterBody2D` cat scene and collision shape.
- `game/scripts/cat.gd` — native movement and per-player input.
- `game/scripts/world.gd` — physics furniture/walls, switch areas, puzzle and friendship behavior.
- `game/resources/living_room.tres` and `room_definition.gd` — editable collision and puzzle layout, including starts, switches, key and door positions.
- `game/scripts/room_view.gd` — isometric projection, illustrated sample-room artwork, cat colors, walking, tail and affection animations. Update this artwork alongside room geometry when adding a house-based room.
- `game/scripts/main.gd` — native Godot controls, HUD, hints, overlays and pause management.
- `game/scripts/input_bindings.gd` — keyboard, two-device stick/D-pad, interact and pause bindings, installed on startup.
- `game/tests/run.gd` — engine integration test suite.

The original browser prototype is retained in `prototype/web/` as a reference and excluded from Godot's asset import. Its Bun package manifest, lockfile, source, dependencies and Playwright suite stay together; to run it, `cd prototype/web` and use the instructions in its README. The native game is the primary project.

## House references

The current living room is an original illustrated **sample**, not a reconstruction of the actual house. No iCloud Photos connection is available and no house media has been retrieved. Attach photographs or a walkthrough in chat, or add files under `game/references/`, for the next level-building pass. Reference media is ignored by Git and Godot. There is no automatic photo-to-level conversion.

## Verify

Import resources first on a fresh checkout:

```sh
godot --headless --path . --editor --import
godot --headless --path . --fixed-fps 60 --script res://game/tests/run.gd --log-file .artifacts/godot/tests.log
```

The test suite loads the actual game scene, sends keyboard, controller and action input through Godot, waits for native physics, and exercises the full cooperative puzzle, invalid interactions, collision blocking, idle proximity and interruption, alternating groomers, pause/resume/restart, hints, help and HUD button signals. Headless testing passed **45 assertions**, with no failures.

For the same suite plus real rendered-viewport PNGs (requires a desktop display):

```sh
godot --path . --fixed-fps 60 --resolution 1280x960 --audio-driver Dummy --script res://game/tests/run.gd --log-file .artifacts/godot/rendered-tests.log -- --capture
```

The rendered run passed **50 assertions**: the same 45 gameplay and UI assertions plus five successful screenshot saves. Evidence is under the ignored `.artifacts/godot/` directory, with engine logs, JSON results, initial-room/boop/groom/completion/help screenshots, and an evidence note. The window manager may constrain the requested viewport size; recorded PNG dimensions describe the actual capture.

Unverified: physical controllers, keyboard rollover, Windows/Linux execution, mobile behavior, standalone exports, and actual-house reconstruction. Controller tests inject two native device events; they do not prove physical controller connectivity. Screenshots show native Godot output rather than the browser prototype. System fonts have platform fallbacks; no external font downloads or network services are required by the native game.

Created in [T3 Code](https://t3.codes).
