# Trily Logged-Out Entry Screen Design

## Background

The authentication flow is created by `AppCoordinator` through `AuthFlowController`. The flow previously opened `LoginViewController` directly. The new design requires a logged-out entry controller first, and `Login by email` should then open the existing login screen.

## Goals

- Add a logged-out entry screen as the first authentication screen.
- Route `Login by email` to the existing `LoginViewController`.
- Route `I'm new` through guest login, then trigger the authenticated callback so `AppCoordinator` replaces `window.rootViewController` with `MainContainerViewController`.
- Route the footer `Sign up` link to the existing `RegisterViewController`.
- Keep the existing login, registration, forgot-password, profile setup, and main-app transitions.
- Match the reference visual direction: white background, top logo, top-right EULA link, bottom agreement checkbox, purple and pink rounded buttons.
- Build the UI with pure-code UIKit, using SnapKit for new and touched constraints.

## Non-Goals

- Do not connect real EULA, User Agreement, or Privacy Policy pages in this pass.
- Do not add third-party login, email verification, or real network requests.
- Do not change the main interface, custom tab bar, Core Data schema, or login validation rules.

## Architecture

Add `AuthEntryViewController`, created by `AuthFlowController` and set as the authentication root. `AuthEntryViewController` only displays the logged-out entry UI and emits user intent. It does not own `AuthService` or perform authentication.

`AuthFlowController` adds `makeAuthEntryViewController()` and changes the default root from `makeLoginViewController()` to `makeAuthEntryViewController()`. The entry screen notifies the container through closures:

- `onLogin`: push `LoginViewController`.
- `onContinueAsGuest`: create a guest user and trigger the authenticated callback. `AppCoordinator` handles the root-controller replacement.
- `onRegister`: push `RegisterViewController`.

The existing `LoginViewController` still handles account/password login, forgot-password routing, and successful-login callbacks. The existing `RegisterViewController` still handles registration and continues to profile setup.

## Behavior

The agreement checkbox defaults to selected to match the reference image. The bottom checkbox can be tapped to toggle state. Tapping `Login by email`, `I'm new`, or `Sign up` only continues when the agreement is selected; otherwise the screen shows a local notice asking the user to agree first. `I'm new` creates a guest user and calls the same authenticated callback used by login; the coordinator then replaces the root controller with `MainContainerViewController`.

The top-right `EULA`, footer `User Agreement`, and `Privacy Policy` links use local placeholder notices for the first version. This keeps clickable feedback without introducing undefined legal content or routes.

## UI

The entry page uses `UIViewController` plus pure-code UIKit. The root view has a white background. The top area contains a left logo and a right `EULA` text button. Prefer an existing asset for the logo when available; otherwise provide a lightweight fallback.

The primary action area sits near the lower half of the screen with two centered fixed-height buttons:

- `Login by email`: purple background, black bold text.
- `I'm new`: pink background, black bold text.

Below the buttons, show `Don't have an account? Sign up`, with `Sign up` opening registration.

The bottom agreement area sits near the safe-area bottom and includes a circular checkbox plus multiline agreement text. Agreement links use underline styling.

## Dependencies

Project conventions require SnapKit for all Auto Layout constraints. Add SnapKit through Swift Package Manager before implementing this UI if it is not already available. The new page and touched auth container constraints should use SnapKit.

## Error Handling

The entry page has no network or persistence operations. The only blocking path is attempting to continue without accepting the agreement, which should show a local toast or notice.

## Verification

There is currently no test target. After implementation, run:

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

If Swift Package resolution or build verification fails because of local network, Xcode, or signing configuration, record the exact command and error.
