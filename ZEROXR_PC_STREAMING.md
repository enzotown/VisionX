# ZeroXR PC VR Streaming — implementation brief

Status: design specification only. No streaming runtime is implemented by this document.

## Goal

Add an optional PC VR mode to the existing ZeroXR iOS app. A Windows PC runs SteamVR and renders the game; ZeroXR receives the stereo stream over the local network and presents it inside the existing headset renderer.

This is an additive feature. Preserve the current native Swift, SwiftUI, Metal and ARKit systems.

## User experience

Add a **PC Streaming** tile to the ZeroXR launcher and a matching page in the library.

The page should provide:
- Discover PC on the same local network, plus manual IP entry.
- Pairing with a one-time confirmation on both devices.
- Connection state: searching, pairing, connected, reconnecting and error.
- Stream quality and network-latency indicators.
- Start/stop session, recenter, audio toggle and controller status.
- A clear compatibility label for the connected PC and input devices.

Do not show a fake “Connected” state: every status must reflect the transport/session state.

## Technical shape

1. **Windows streamer**: a separate companion process/service on Windows. It integrates with SteamVR/OpenVR and captures the rendered stereo frames.
2. **Transport**: low-latency video and audio transport over the local network, with discovery, authenticated pairing, reconnect and congestion handling.
3. **iOS receiver**: a Swift module that decodes the stream using supported Apple media APIs and supplies stereo textures to the existing Metal compositor.
4. **Pose/input bridge**: send supported head pose and input events to the PC. Start with head pose and a clearly labelled limited-input mode; add full controller emulation only after a reliable, platform-compliant input path is proven.
5. **Session coordinator**: owns lifecycle, permissions, network state, telemetry and safe shutdown. Streaming is opt-in and local-network-only by default.

## Upstream evaluation

Evaluate existing open-source PC VR streaming projects as protocol/reference implementations before writing a custom protocol. Verify current smartphone/iOS support, platform constraints, exact upstream revision and license obligations. Do not copy binaries, assets or code until the relevant licenses and notices are reviewed. Prefer a documented adapter or independently implemented compatible client where feasible.

A phone is not automatically equivalent to a standalone Quest headset. Tracking quality, controller availability, display timing, thermal limits and viewer optics depend on the iPhone model and attached hardware. Show capability detection and graceful fallbacks.

## Delivery milestones

### M0 — feasibility spike
- Confirm a supported iOS receiver path and Windows SteamVR streamer path.
- Prove stereo video decode and display in a standalone test view.
- Measure end-to-end latency, dropped frames, thermal load and Wi-Fi stability.
- Confirm whether head pose can be returned to the PC at the required cadence.

### M1 — receive-only prototype
- Add the PC Streaming launcher tile and connection screen.
- Pair with a Windows streamer and display a test stereo stream.
- Add explicit start/stop and connection/error states.

### M2 — tracked PC VR
- Integrate head-pose uplink and recenter.
- Add prediction and timing validation.
- Keep 3DoF as a fallback when ARKit world tracking is unavailable.

### M3 — input and polish
- Add supported controller input, audio, quality presets and reconnect.
- Add diagnostics and accessibility/comfort settings.
- Validate on each supported iPhone/viewer combination.

## Privacy and safety

- Pair explicitly; never accept an unknown PC silently.
- Do not transmit camera frames, room scans, Photos or raw hand images.
- Send only the pose and input data required for the active session.
- Show a persistent streaming indicator and a one-tap disconnect action.
- Do not expose the streamer to the public internet by default.

## Definition of done

The feature is not complete until a real Windows SteamVR session can be paired, streamed, tracked and stopped on a supported iPhone, with measured performance and tests. A mock screen or test pattern is not a completed streaming implementation.
