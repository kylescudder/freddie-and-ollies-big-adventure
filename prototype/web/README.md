<img src="assets/icon.svg" width="64" height="64" alt="">

# Freddie & Ollie’s Big Adventure

A local two-player puzzle game featuring a white cat with blue eyes (Freddie) and a black cat with green eyes (Ollie). These name assignments are provisional.

The first playable level is an original illustrated sample living room, not a reconstruction of the actual house. Both cats must stand on separate switches together, collect a key, and meet at the green door. Nearby cats automatically boop after five seconds idle, then alternate grooming. Movement interrupts the interaction.

## Run locally

Use Bun **1.4.2**, matching `packageManager` in `package.json`:

```sh
bun install --frozen-lockfile
bun run dev
```

Open the localhost URL printed by Vite. This is a browser-local React and TypeScript game; no account, database or server API is required. It uses Vite rather than a full application framework because all gameplay runs locally. Typography uses Google Fonts with local fallbacks.

| Cat | Move | Interact |
| --- | --- | --- |
| Freddie | W A S D | E |
| Ollie | Arrow keys | / |

Both players can move at the same time on one keyboard. Keyboard rollover depends on the keyboard hardware. Touchscreen direction and interaction buttons are available beneath each player’s controls. Escape pauses; the circular arrow restarts the room. The hint button explains the current puzzle step.

## House references

No iCloud Photos connection is available in this session; no house media has been retrieved. Attach room photos or a walkthrough in chat, or add files to the project, for the next level-building pass. Useful references include each room from opposing corners, doorways connecting rooms, and furniture at cat height.

The **Your house** panel previews locally selected images and videos using temporary browser object URLs. Files stay in the current tab, clear on reload, and are not uploaded or automatically turned into levels. The reference panel is not a replacement for attaching source media in chat or putting it in the project.

## Verification

```sh
bun run build
bun run test:e2e
```

The Playwright suite runs Chromium against this checkout on port 4173. It checks the complete cooperative puzzle, single-switch and distant-interaction failures, nearby idle interactions and interruption, furniture collision, pause/resume/restart, mobile touch movement, local image preview/removal, and desktop/mobile overflow. Tests use a virtual animation clock for repeatable movement. If Chromium is missing, install it with `bunx playwright install chromium`.

Screenshots and the HTML report are saved under the ignored `.artifacts/co-op/` directory. The initial verification passed all five tests. Physical multitouch, real keyboard rollover, Safari/Firefox, actual-house reconstruction, and real video-file preview remain unverified. No gamepad support is implemented.

Created in [T3 Code](https://t3.codes).
