# VisionX Upgrade Plan

This document tracks the next additive upgrade of VisionX. It is intentionally a plan first: inspect the existing native implementation before changing runtime code, and ship each feature in small tested increments.

## Product direction

VisionX should become a capable phone-powered XR platform for compatible phone viewers, not just a Cardboard demo. Keep the current native Swift, SwiftUI, Metal and ARKit foundation. Preserve the working renderer, tracking, passthrough, WebXR, media, environments and games.

## Product areas

### 1. OS shell and multitasking
- Improve the launcher into a customizable spatial home screen.
- Add a persistent dock, app switcher, recent apps and window focus controls.
- Support multiple independently managed floating windows where the current renderer can support them.
- Add a Control Center / quick panel for passthrough, tracking mode, brightness, audio, recenter and comfort settings.
- Add notifications and a clear permissions/privacy center.
- Persist layout and preferences locally.

### 2. App and experience library
- Add a local library/catalog for installed experiences, favorites, categories and recently used items.
- Define a documented app/experience manifest and capability model.
- Support bundled native experiences and trusted web experiences first.
- Add import/export of user-created environment and media packages.
- Treat downloadable executable code as a separate, security-reviewed future project; never silently execute arbitrary packages.

### 3. Social and multiplayer foundation
- Design accounts as optional; local/offline use must continue without sign-in.
- Add friend codes/invites, presence, room discovery and private sessions.
- Define a versioned room protocol for avatar pose, head pose, hand pose, room state and shared object events.
- Add voice chat only with explicit microphone permission and visible mute/leave controls.
- Use interpolation, rate limits, reconnect handling and host migration or clear host ownership.
- Do not transmit camera frames, raw hand images, Photos content or precise room scans. Share only the minimum opt-in avatar/interaction data.
- Start with a small two-person shared room prototype before scaling.

### 4. Input and accessories
- Improve Bluetooth game-controller support using GameController APIs, including connection state, mapping and per-game controls.
- Add configurable gaze, pinch, tap and controller input bindings.
- Add keyboard and pointer support where iOS permits.
- Clearly show which input modes are available on the current device.

### 5. Browser and media tools
- Improve WebXR compatibility and diagnostics; add robust downloads and file handoff where iOS APIs allow.
- Add tab management, bookmarks, history, reader/fullscreen controls and privacy controls.
- Improve media library filtering, playlists, subtitles and playback controls.
- Keep imported files user-selected and use security-scoped bookmarks where needed.

### 6. Environments and creation tools
- Add an environment browser with preview, favorites, download size and storage management.
- Support user-imported 360 photospheres and panoramas.
- Add a lightweight scene/room editor for placing supported primitives, labels, images and web panels.
- Add save, duplicate, export and reset for user-created scenes.
- Shared environments should synchronize only supported scene data, not raw room scans.

### 7. Reliability and device compatibility
- Keep iPhone-only capabilities optional and capability-gated.
- Detect LiDAR, ARKit world tracking, camera formats, hand tracking, controller and external display availability at runtime.
- Provide a 3DoF fallback and a clear compatibility screen.
- Track frame rate, thermal state, memory pressure, dropped frames and network quality.
- Add automated tests and Simulator coverage for every new model, state transition and protocol.

## Suggested delivery order

1. **Foundation audit:** inspect the current app shell, window manager, settings, persistence, project generation and tests. Record what already exists; do not duplicate it.
2. **OS productivity pass:** dock, recent apps, window management, quick settings and app library using existing architecture.
3. **Controller pass:** GameController discovery, input mapping and test harness.
4. **Experience library:** manifests, categories, favorites, recents and safe import of data-only packages.
5. **Environment tools:** environment browser and lightweight scene editor.
6. **Multiplayer prototype:** protocol specification, local mock transport, then a two-user private-room proof of concept.
7. **Polish and compatibility:** accessibility, localization, privacy review, performance and device matrix.

## Upstream and licensing rules

VisionX contains code and assets with different origins and licenses. Before copying or adapting anything from Afterglow, CardboardXR, Cardboard SDK, or another project:
- Verify the exact upstream repository, revision, license and file-level notices.
- Preserve copyright, attribution and required license files.
- Keep third-party components and exceptions documented in THIRD_PARTY_NOTICES.md and LICENSE-EXCEPTIONS.md as applicable.
- Do not assume that a fork makes every upstream asset or binary redistributable.
- Prefer clean, documented adapters over copying large unrelated subsystems.

## Engineering rules

- Add to the existing project; do not delete or rebuild the current app.
- Read the relevant source files and tests before editing.
- Preserve current behavior unless a change is explicitly required.
- Avoid introducing a new engine or a large dependency for features that native iOS frameworks already cover.
- Keep network features opt-in and privacy-minimal; local functionality must remain useful offline.
- Implement one vertical slice at a time: model, UI, behavior, tests, documentation.
- Run the available tests/build checks and report what was actually verified. Never label Simulator-only results as device-tested.

## Definition of done for each feature

- It is reachable from the existing UI and has a working action, not a decorative placeholder.
- It has loading, empty, error and permission-denied states where relevant.
- It persists state appropriately and handles app relaunch.
- It has tests for its core logic and does not regress existing tests.
- It has accessibility labels and respects reduced-motion/comfort settings.
- Documentation states device requirements, privacy behavior and verification status.
