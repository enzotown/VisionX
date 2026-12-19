# ZeroXR Android

This is an Android WebView wrapper for the existing ZeroXR browser preview. The original website is bundled locally at `app/src/main/assets/index.html`, so the interface opens without a hosted website.

## Build

The GitHub Actions workflow at `.github/workflows/android-apk.yml` builds a debug APK on pushes to this branch and uploads it as the `ZeroXR-Android-debug` artifact.

This packages the current web interface. It does not implement native 6DoF tracking, a native WebXR runtime, PC streaming, or native app installation.
