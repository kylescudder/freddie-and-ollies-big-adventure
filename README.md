<img src="assets/icon.svg" width="64" height="64" alt="">

# Freddie & Ollie’s Big Adventure

A **native Godot 4 game written in GDScript**. Two players explore a **3D living room in third person**, on split screen, as a white, blue-eyed cat (Freddie) and a black, green-eyed cat (Ollie). The name assignments are provisional.

The playable level is our house, rebuilt from the walkthrough videos. Downstairs are the hallway, living room and kitchen, with the yard out back. Upstairs are the landing, office, bedroom and bathroom. To solve the puzzle, one cat stands on the paw switch in the kitchen while the other stands on the one in the office. Then a cat jumps onto the bed for the treats, and both cats meet at the automatic feeder for breakfast. Cats can climb the stairs and jump onto furniture, and each player has their own orbiting camera that pulls in rather than clipping through walls. The cats have solid bodies, so they bump into each other instead of passing through. A moving cat stops against an idle one, and a cat that jumps at its partner lands beside it rather than inside it. Cats boop after five seconds idle nearby, then take turns grooming each other. They only do this when they are on the same level with nothing in between. Moving either cat interrupts affection. Godot handles 3D character movement, collision, switch areas, native UI, input and rendering; no browser, React or Bun is needed to run this version.

## Play

Tested with **Godot 4.7.2** on macOS.

- **Mac:** double-click `Play.command`, or run `./Play.command` in a terminal. The launcher requires Godot installed on PATH or at `/Applications/Godot.app`.
- **Godot editor:** import `project.godot` and press **F5**.
- **Terminal:** run `tools/godot` from this directory.
- **Nix / NixOS:** run `nix run` from this checkout (see below).

| Cat | Move | Interact | Jump | Camera | Controller |
| --- | --- | --- | --- | --- | --- |
| Freddie (left screen) | W A S D | E | Space | Q / C, or right-drag the mouse | Device 0: left stick / D-pad move, right stick camera, A interact, B jump |
| Ollie (right screen) | Arrow keys | / | Enter | , / . | Device 1: same layout |

Movement is relative to each player's own camera. Players share a keyboard or use two controllers; keyboard and controller input can coexist. **Escape** or controller **Start** pauses/resumes, **R** restarts, **H** toggles a hint, and **F1** opens help. Losing window focus pauses gameplay. The HUD also has native pause, restart and help buttons. Keyboard rollover depends on the keyboard hardware. Physical controllers have not yet been tested.

This is a desktop project, not a standalone exported `.app`: use the installed Godot engine to play. The launcher imports resources automatically on its first run. Export templates are not installed on this machine. Mobile touch controls and a mobile export are not part of this port.

## Nix / NixOS

This follows the setup in `how-to-zombie`: `nix run` plays the writable checkout, `nix develop` provides Godot, `tools/godot` launches it, and `.envrc` enables optional direnv integration. `flake.lock` uses the same pinned nixpkgs revision and `godot_4_7` package. No Steam or unfree packages are needed.

From the repository root, with Nix's `nix-command` and `flakes` features enabled:

```sh
nix run                         # play; imports resources automatically
nix run . -- -e                  # open the Godot editor
nix develop                     # enter the development shell
# Inside the shell:
tools/godot                     # play
tools/godot -e                   # edit
```

The flake declares the same platforms as `how-to-zombie`: x86_64 Linux, aarch64 Linux, and Apple Silicon macOS, subject to Godot availability in pinned nixpkgs. It uses native Godot dependencies on NixOS; `steam-run` is unnecessary. Graphics still require a desktop session and working host GPU drivers.

Like `how-to-zombie`, the run package is a checkout launcher, not a standalone game export: run it from this repository. Extra arguments are passed unchanged to Godot. The wrapper can also run outside Nix, using `GODOT=/path/to/godot`, Godot on PATH, or `/Applications/Godot.app` on macOS. It imports on first launch and after GDScript files change. To enable direnv, run `direnv allow` in the checkout.

Nix only sees Git-indexed files for a local Git flake ([Nix documentation](https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix.html)). The two flake files have intent-to-add entries in this checkout so Nix can see them without staging their contents. When sharing or committing this project, include the launcher, native scenes, scripts, and assets:

```sh
git add flake.nix flake.lock .envrc .gitignore Play.command project.godot tools game assets
nix run
```

To check the flake and run the engine suite using the pinned Godot:

```sh
nix flake check
nix develop --command tools/godot --headless --fixed-fps 60 --script res://game/tests/run.gd --log-file .artifacts/godot/nix-tests.log
```

Nix is not installed on the development Mac, so `nix run`, `nix develop`, package evaluation, and `nix flake check` remain unverified here. The shared Bash launcher is checked with ShellCheck and exercised against the locally installed Godot engine. `flake.lock` was copied unchanged from `how-to-zombie`; it was not regenerated by a local Nix installation.

## Source

- `project.godot` — main project, viewport and renderer settings.
- `game/scenes/main.tscn` — native game scene.
- `game/scenes/cat.tscn` — reusable `CharacterBody3D` cat scene and capsule collision.
- `game/scripts/cat.gd` — camera-relative 3D movement, gravity, jumping, per-player input, and the cat-to-cat hitboxes (a spine capsule and head sphere that turn with the model).
- `game/scripts/cat_model.gd` — procedural 3D cat model: fur and eye colours, walk cycle, tail, boop and grooming poses.
- `game/scripts/camera_rig.gd` — third-person orbit camera on a collision-aware spring arm.
- `game/scripts/world.gd` — switch areas, cat-to-cat separation, puzzle and friendship behaviour (including line-of-sight and same-level checks).
- `game/scripts/house.gd` — the two-storey house: rooms, walls cut around doors and windows, stairs, furniture, outdoor surroundings and lighting. It is authored in real-world metres and scaled ×2 to cat height. Each solid piece adds its own collision.
- `game/scripts/house_textures.gd` — procedural floorboard, carpet, tile, brick and tartan textures.
- `game/scripts/puzzle_props.gd` and `meshes.gd` — paw switches, the treat pouch, feeder glow and shared mesh helpers.
- `game/resources/our_house.tres` and `room_definition.gd` — puzzle layout: cat starts, switches, treats and feeder positions.
- `game/scripts/main.gd` — split-screen viewports, HUD, hints, overlays, mouse camera and pause management.
- `game/scripts/input_bindings.gd` — keyboard, two-device stick/D-pad, interact, jump, camera and pause bindings, installed on startup.
- `game/tests/run.gd` — engine integration test suite.

The earlier 2D isometric Godot version is kept in `prototype/isometric/` (run it with `godot --path prototype/isometric`). The original browser prototype is retained in `prototype/web/`. Both are references only and are excluded from the main project's import by `prototype/.gdignore`. The web prototype's Bun package manifest, lockfile, source, dependencies and Playwright suite stay together; to run it, `cd prototype/web` and use the instructions in its README. The native game is the primary project.

## House references

The current living room is an original illustrated **sample**, not a reconstruction of the actual house. No iCloud Photos connection is available and no house media has been retrieved. Attach photographs or a walkthrough in chat, or add files under `game/references/`, for the next level-building pass. Reference media is ignored by Git and Godot. There is no automatic photo-to-level conversion.

## Verify

Import resources first on a fresh checkout:

```sh
godot --headless --path . --editor --import
godot --headless --path . --fixed-fps 60 --script res://game/tests/run.gd --log-file .artifacts/godot/tests.log
```

The test suite loads the actual game scene, sends keyboard, controller and action input through Godot, waits for native 3D physics, and exercises camera-relative movement, camera orbit, jumping onto furniture, climbing the stairs, walking between rooms through doorways, camera wall clearance, cats blocking each other from the side, head-on, from behind and when jumping, the full cooperative puzzle, invalid interactions, collision blocking, idle proximity (including no interaction through furniture or across levels) and interruption, alternating groomers, pause/resume/restart, hints, help and HUD button signals. Headless testing passed **119 assertions** (130 with rendered captures), with no failures.

For the same suite plus real rendered-viewport PNGs (requires a desktop display):

```sh
godot --path . --fixed-fps 60 --disable-vsync --resolution 1280x800 --audio-driver Dummy --script res://game/tests/run.gd --log-file .artifacts/third-person/rendered-tests.log -- --capture
```

The rendered run passed **89 assertions**: the same 78 gameplay and UI assertions plus eleven screenshot saves. Screenshots cover the start view, camera orbit and eye colours, jumping, camera wall clearance, the switches, completion, boop, groom, help, cats touching nose to nose, and an 800×500 window. Evidence is under the ignored `.artifacts/third-person/` directory. The window manager may constrain the requested viewport size; recorded PNG dimensions describe the actual capture.

Unverified: physical controllers, keyboard rollover, Windows/Linux execution, mobile behavior, standalone exports, and actual-house reconstruction. Controller tests inject two native device events; they do not prove physical controller connectivity. Screenshots show native Godot output rather than the browser prototype. System fonts have platform fallbacks; no external font downloads or network services are required by the native game.

Created in [T3 Code](https://t3.codes).
