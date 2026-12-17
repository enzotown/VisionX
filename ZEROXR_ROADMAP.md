# ZeroXR platform roadmap

This roadmap describes additive work on the existing native iOS XR app. It is not a claim that these future features already work.

## Existing foundation to preserve

The current codebase already contains a Metal stereo renderer, ARKit tracking and passthrough, hand tracking, WebXR browser support, media and photosphere playback, spatial windows, a launcher/dock, settings, games, and logging/performance instrumentation. Improve these systems rather than replacing them.

## Priority 1 — Make the XR experience feel better

- Audit motion-to-photon latency, pose prediction error, frame pacing, dropped frames and thermal throttling on real supported devices.
- Add a guided viewer calibration flow for lens alignment, eye spacing assumptions, screen placement and comfortable fit.
- Make recentering obvious and reliable; add a quick comfort panel for passthrough, brightness, render quality and tracking mode.
- Improve world-locked stability and depth/occlusion where device hardware supports it.
- Add clear tracking-quality and capability indicators, with a graceful fallback when 6DoF or LiDAR is unavailable.
- Keep movement comfortable: default to stationary interactions, offer teleport/snap-turn options where locomotion is added, and respect reduced motion.

## Priority 2 — ZeroXR home and app library

- Rebrand the launcher, dock, settings and onboarding as ZeroXR.
- Build a real library with installed experiences, favorites, categories, recents and search.
- Add app detail pages with screenshots, input requirements, device compatibility, permissions and storage use.
- Support trusted WebXR experiences and bundled native experiences first.
- Treat imported packages as data until they pass validation; never execute arbitrary downloaded code.

## Priority 3 — Inputs and accessories

- Improve Bluetooth controller discovery and per-game mappings using Apple's GameController framework.
- Add a controller test/calibration screen and show connection/battery state when available.
- Keep gaze, pinch, touch and controller inputs configurable and expose which are supported on the current device.
- Add keyboard and pointer support where iOS permits.

## Priority 4 — Social and multiplayer

- Make accounts optional; preserve offline use.
- Add friend codes, invites, private rooms and a basic presence list.
- Start with a small shared-space prototype: two users, simple avatars, head/hand pose and a few synchronized object events.
- Use explicit opt-in, visible mute/leave controls and minimal network data. Never upload camera frames, Photos, raw hand images or precise room scans.
- Add voice only after permissions, moderation, mute and safety controls are designed.

## Priority 5 — More experiences and Quest-inspired compatibility

- Add a curated ZeroXR experience catalog and developer documentation.
- Support WebXR content that already targets browser-based XR APIs.
- Native Quest titles are not drop-in iOS apps. Each title needs a compatible iOS/WebXR port, a licensed cross-platform build, or an optional streaming solution from hardware that can run it.
- Keep compatibility labels explicit: Native iOS, WebXR, streamed, or unsupported.
- Respect upstream licenses, asset rights, attribution and platform rules before adapting any third-party project.

## Delivery rules

1. Inspect the relevant implementation and tests before editing.
2. Ship one small vertical slice at a time: model, UI, behavior, tests and docs.
3. Preserve existing functionality and keep changes additive.
4. Run the available Simulator tests/build checks; report separately what has and has not been tested on a physical iPhone and viewer.
5. Do not promise Quest-level tracking, optics or controller support from phone hardware that does not provide it.