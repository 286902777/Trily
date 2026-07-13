# Loading Manager Design

## Goal

Add a reusable full-screen loading overlay for UIKit view controllers in Trily.

## Scope

- Create a shared loading utility under `Trily/UI/Shared`.
- Expose simple `UIViewController` helpers: `showLoading(message:)` and `hideLoading()`.
- Keep the implementation pure UIKit with SnapKit constraints.
- Keep all UI work on the main actor.

## Behavior

- `showLoading(message:)` covers the current controller view with a translucent overlay.
- The overlay blocks touches by default to prevent repeated submissions.
- The center panel shows a spinning activity indicator and an optional message.
- Showing a new loading overlay dismisses any existing one first.
- `hideLoading()` removes the current overlay with a short fade animation.

## Verification

The project currently has no test target, so verification is a simulator build:

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```
