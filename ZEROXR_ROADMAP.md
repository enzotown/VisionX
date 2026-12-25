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

## Priority 3 — Controller support and spatial pointers

- Use Apple's GameController framework for Bluetooth discovery, connection state, input profiles and supported motion data.
- Explicitly test Nintendo Switch Joy-Con (left/right separately and paired), Nintendo Switch Pro Controller, and common MFi/Bluetooth controllers on each supported iOS version. Do not promise motion tracking for a controller unless iOS exposes its motion sensors.
- Add a controller setup screen showing the detected controller name, button/stick test, supported motion capabilities, battery when available, and configurable mappings.
- Add a Quest-style controller ray: a visible beam emitted from the controller pose, a small reticle at the ray hit point, hover/highlight feedback, and trigger/A-button selection. Use the controller's reported attitude when available; otherwise provide a clearly labelled fallback based on head/gaze direction plus stick adjustment.
- Map common actions consistently: primary trigger/A = select, B = back, menu = system menu, left stick = movement/scroll, right stick = snap turn or pointer adjustment. Allow per-game remapping and avoid hard-coding assumptions about Joy-Con button labels.
- Keep gaze, pinch, touch and controller input available together. Show which input methods are active and provide a recenter action.
- Do not imply that a Joy-Con has Quest Touch Controller 6DoF tracking: phone-based XR and most Bluetooth pads provide limited pose information. The ray must degrade gracefully when full controller pose is unavailable.

## Priority 4 — Social and multiplayer

- Make accounts optional; preserve offline use.
- Add friend codes, invites, private rooms and a basic presence list.
- Start with a small shared-space prototype: two users, simple avatars, head/hand pose and a few synchronized object events.
- Use explicit opt-in, visible mute/leave controls and minimal network data. Never upload camera frames, Photos, raw hand images or precise room scans.
- Add voice only after permissions, moderation, mute and safety controls are designed.

## Priority 5 — Quest-inspired game compatibility

- First support WebXR games and experiences that already run in the built-in browser.
- A native Quest/Android APK is not an iOS app and cannot simply be installed or launched by ZeroXR. Android APK compatibility requires a real Android runtime/translation layer for iOS, and no such runtime is currently integrated in this repository.
- Investigate an open-source, legally compatible runtime only after verifying that it can run on iOS 26, supports the iPhone hardware, and can expose its rendered frames and input to ZeroXR without private APIs or unsafe security workarounds.
- For titles that cannot run locally, consider optional streaming from a separate compatible computer/device; label this as streaming, not native iPhone execution.
- Each catalog entry must state its compatibility type: Native iOS, WebXR, Streamed, Experimental runtime, or Unsupported.
- Do not promise Quest Store compatibility or claim that arbitrary Quest APKs work. Require users to have the rights to any game files they provide, and respect upstream licenses, asset rights, attribution and platform rules.

## Delivery rules

1. Inspect the relevant implementation and tests before editing.
2. Ship one small vertical slice at a time: model, UI, behavior, tests and docs.
3. Preserve existing functionality and keep changes additive.
4. Run the available Simulator tests/build checks; report separately what has and has not been tested on a physical iPhone and viewer.
5. Do not promise Quest-level tracking, optics or controller support from phone hardware that does not provide it.
