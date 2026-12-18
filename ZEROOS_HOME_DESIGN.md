# ZeroOS / ZeroXR Home — implementation brief

Status: approved product direction; design specification only. This file does not claim that the new interface or the planned features are implemented.

## Product identity

- **ZeroOS** is the platform identity.
- **ZeroXR** is the iPhone-powered XR experience.
- Use the user's uploaded hand-drawn mark as the visual reference for the ZeroOS symbol. Do not trace it into a final production logo without a separate approved vector refinement.
- Small system signature: **Powered by ZeroOS**.
- Keep the GitHub repository name `VisionX` and historical Xcode target/source names unchanged in this UI pass.

## Non-negotiable direction

- Do not keep the existing Afterglow HomeMenu tile grid as the final home screen.
- Do not rebuild the renderer or remove working apps.
- Build a new ZeroXR Home experience on top of the existing Metal stereo renderer, ScenePanel interaction system, WindowManager, and app launch callbacks.
- Keep the existing compact dock/quick controls available as a secondary system layer, not as the primary Home screen.
- All visible controls must have real actions; mark unavailable capabilities as Coming Soon rather than presenting fake functionality.

## Home screen concept

A premium, spatial OS dashboard with a dark charcoal / near-black background, restrained violet and cyan accents, large readable typography, rounded translucent panels, and generous spacing.

### Header and status
- ZeroOS symbol and **ZeroXR** wordmark.
- Small **Powered by ZeroOS** signature.
- Local time/date.
- Device status where available: battery, tracking mode, controller connection, and performance/thermal state. Never fabricate unavailable values.

### Main navigation
- Home
- Library
- Store
- Cinema
- Worlds
- Workspace
- Settings

### Featured area
- One large featured experience card with artwork, title, short description, and a clear Launch action.
- Featured content must be bundled or trusted/curated. Do not execute arbitrary downloaded code.

### Library
- Installed experiences, games and apps.
- Categories, favorites, recents, and search.
- Compatibility labels: Native iOS, WebXR, Streamed, or Unsupported.
- Show actual installed counts; do not show a hard-coded count.

### Store
- A catalog shell for curated WebXR experiences and bundled/native experiences.
- Detail pages include screenshots, description, input requirements, compatibility, permissions and storage.
- No fake purchase flow. Start with free/trusted entries and a clear unavailable state if no catalog backend exists.
- Quest APKs are not installable iOS apps. A Quest title requires a licensed iOS/WebXR port or a compatible streaming host.

### Cinema
- A cinema environment using the existing media playback pipeline.
- Large virtual screen, playback controls, screen size/distance controls, and supported local media sources.
- Environment choices only where existing assets/rendering support them; otherwise label as planned.

### Worlds and Workspace
- Worlds: existing places/photospheres and supported immersive web scenes.
- Workspace: existing browser and spatial windows, with multi-window behavior preserved.
- Keep each app's existing working launch route.

### Profile and ZeroOS points
- Profile is optional and works locally without an account.
- A local XP/points counter can be earned through defined in-app milestones only.
- Clearly distinguish earned XP from money, store credit, or a purchasable currency.
- Do not display a made-up points balance or claim cloud sync unless implemented.

## Interaction and accessibility

- Large gaze/pinch targets and touch fallback.
- Controller support only when detected and mapped.
- Stable focus/hover state, clear selected state, and predictable Back/Home behavior.
- Reduce motion option, comfortable transitions, high contrast, and readable text.
- Show tracking quality and capability fallbacks for the actual device.

## iPhone 11 / Samsung Gear VR constraints

- iPhone 11 has no LiDAR. Do not promise LiDAR depth occlusion or LiDAR-dependent room scanning.
- Use the existing 3DoF/head-pose and stereo paths where supported; expose limitations honestly.
- Samsung Gear VR was designed around supported Samsung Galaxy phones. With an iPhone it is only a passive phone holder; do not imply Gear VR electronics, controller pairing, or native Gear VR calibration are supported.
- A stereo side-by-side image is expected in a phone VR viewer. Add viewer calibration controls only for parameters the renderer can actually apply; they cannot compensate for missing or mismatched physical lenses.
- Test lens alignment and stereo separation on the actual phone/viewer before claiming the double-image issue is fixed.

## Delivery sequence

1. Implement the new ZeroXR Home screen and navigation using the current ScenePanel / WindowManager architecture.
2. Wire Home navigation to existing Browser, Media, Files, Games, Places and Settings implementations.
3. Add Library metadata and real installed/recent counts.
4. Build Cinema mode around existing media playback.
5. Add a curated Store catalog model and detail view; no arbitrary executable package installation.
6. Add local profile/XP only after defining real earning events.
7. Add device capability and headset calibration screens, then verify on iPhone 11 + the physical viewer.
8. Separately implement PC streaming after the existing `ZEROXR_PC_STREAMING.md` design has been reviewed and a Windows streamer/receiver path is selected.

## Acceptance criteria

- The old Afterglow HomeMenu grid is no longer the primary Home experience.
- Every visible navigation item either opens a working feature or clearly says Coming Soon.
- Existing apps, WebXR, media playback, games, windows, dock and tracking paths are not regressed.
- Counts and status values are sourced from real app/device state.
- No feature is described as tested until a build and the relevant device test have passed.
