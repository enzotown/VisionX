# ZeroXR controller and Quest compatibility design

Status: design specification only. This document does not claim that the features are implemented or tested.

## 1. Bluetooth controllers

Use the existing `app/Afterglow/Input/Controllers.swift` GameController-based foundation rather than introducing a second controller manager.

Initial devices to test:
- Nintendo Switch Joy-Con (left and right independently, then paired where iOS supports it).
- Nintendo Switch Pro Controller.
- Other standard Bluetooth/MFi game controllers.

The setup screen should show connection state, controller name, available inputs, battery if exposed by iOS, and whether motion/attitude data is available. Joy-Con support must be verified on the actual iOS version and hardware; do not infer motion support merely because a controller connected.

## 2. Quest-style pointer

When the controller exposes a usable attitude/pose:
1. Derive a ray origin and direction from the controller pose in the headset coordinate frame.
2. Cast the ray into ZeroXR's interaction scene.
3. Render a thin beam and a reticle at the nearest valid interaction target.
4. Highlight the target on hover.
5. Select on trigger or the mapped primary button; back/menu actions remain separate.
6. Recenter and calibrate the controller-to-headset offset.

When the controller does not expose a usable pose, offer a fallback pointer driven by head/gaze direction and stick adjustment. Clearly label this as a fallback; it is not 6DoF controller tracking.

## 3. Quest and Android game support

Do not add a fake APK launcher. Android/Quest APKs cannot run natively on iOS.

A real compatibility effort must first prove:
- A lawful, open-source runtime exists that can be built for iOS 26 and the target iPhone.
- It can execute the required Android/OpenXR application code without private APIs or security bypasses.
- It can render into ZeroXR's stereo Metal pipeline and translate tracking/controller input.
- It has acceptable performance, thermal behavior, licensing and app-distribution compatibility.

Until that proof exists, support WebXR games locally and classify Android/Quest APKs as unsupported or experimental. A separate PC/device streaming mode may be evaluated as a different feature.

## 4. Acceptance tests

- Connect and disconnect each target controller without restarting ZeroXR.
- Verify buttons and sticks in a live input tester.
- Verify the pointer ray, reticle, hover and select action on real spatial UI targets.
- Confirm fallback behavior when motion data is absent.
- Confirm controller loss returns interaction to gaze/hand/touch input.
- Run tests on physical devices; Simulator results alone do not establish Bluetooth motion compatibility.
