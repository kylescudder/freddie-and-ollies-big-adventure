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

To check the flake and run the engine suites using the pinned Godot:

```sh
nix flake check
nix develop --command tools/test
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
- `game/tests/run.gd`, `unit.gd` and `suite.gd` — the engine test suites and their shared harness; `tools/test` runs them.

The earlier 2D isometric Godot version is kept in `prototype/isometric/` (run it with `godot --path prototype/isometric`). The original browser prototype is retained in `prototype/web/`. Both are references only and are excluded from the main project's import by `prototype/.gdignore`. The web prototype's Bun package manifest, lockfile, source, dependencies and Playwright suite stay together; to run it, `cd prototype/web` and use the instructions in its README. The native game is the primary project.

## House references

The current living room is an original illustrated **sample**, not a reconstruction of the actual house. No iCloud Photos connection is available and no house media has been retrieved. Attach photographs or a walkthrough in chat, or add files under `game/references/`, for the next level-building pass. Reference media is ignored by Git and Godot. There is no automatic photo-to-level conversion.

## Verify

Run both engine suites headless from a fresh checkout (the launcher imports resources first):

```sh
tools/test                       # uses GODOT, Godot on PATH, or /Applications/Godot.app; needs jq
nix develop --command tools/test # pinned Godot, jq and ShellCheck
```

`tools/test` passes only when every check passes, every named scenario runs at least one check, each suite reaches its end with no engine or script errors, and the check count stays at or above the floor recorded in the script. A watchdog stops a stalled run instead of letting it hang. Logs and `*-results.json` files are written to the ignored `.artifacts/godot/` directory, and CI uploads them on every pull request.

- `game/tests/run.gd` loads the configured main scene and plays it with real keyboard, controller and mouse events through Godot's input and GUI, then waits for native 3D physics. It covers each player's controls moving only their own cat and camera, camera-relative movement and orbit, jumping onto furniture, climbing the stairs, walking between rooms, camera wall clearance, and cats blocking each other from the side, head-on, from behind and when jumping. It also plays the full cooperative puzzle with the HUD goal and prompts at each step, and checks that the switches must be held at the same time. Other checks cover invalid and distant interactions, idle boop and grooming (including no interaction through furniture or across floors), and pause, help, hint and restart from both the HUD buttons and the hotkeys (Escape, controller Start, F1, H, R). Pausing on lost window focus is checked by emitting the window's focus signal.
- `game/tests/unit.gd` checks the game's rules directly: separate key and controller-device bindings for each player, the distance, height and line-of-sight rules for socialising, pushing overlapping cats apart, and pause and restart with the paw switches.

For the same e2e suite plus real rendered-viewport PNGs (requires a desktop display):

```sh
tools/godot --fixed-fps 60 --disable-vsync --resolution 1280x800 --audio-driver Dummy --script res://game/tests/run.gd --log-file .artifacts/third-person/rendered-tests.log -- --capture
```

Screenshots cover the start view, camera orbit and eye colours, jumping, camera wall clearance, the switches, completion, boop, groom, help, cats touching nose to nose, and an 800×500 window. Evidence is under the ignored `.artifacts/third-person/` directory. The window manager may constrain the requested viewport size; recorded PNG dimensions describe the actual capture. The prototypes under `prototype/` keep their own old tests, which are not run.

Unverified: physical controllers, keyboard rollover, Windows/Linux execution, mobile behavior, standalone exports, and actual-house reconstruction. Controller tests inject two native device events; they do not prove physical controller connectivity. Screenshots show native Godot output rather than the browser prototype. System fonts have platform fallbacks; no external font downloads or network services are required by the native game.

Created in [T3 Code](https://t3.codes).
