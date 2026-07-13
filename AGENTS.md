# AGENTS.md

This file defines project conventions for AI agents and automation tools working in this repository. Read this file before changing code, and prioritize these project rules.

## Project Overview

- Project name: `Trily`
- Type: iOS UIKit app
- Project file: `Trily.xcodeproj`
- Main target: `Trily`
- Entry points:
  - `Trily/AppDelegate.swift`
  - `Trily/SceneDelegate.swift`
  - `Trily/ViewController.swift`
- Current UI stack: UIKit + pure-code UI. Do not build business screens with storyboard.
- List component convention: use `UICollectionView` for all lists.
- Constraint library convention: use SnapKit for all Auto Layout constraints.
- Current Swift settings: Swift 5 with default MainActor isolation enabled.
- Current dependency management: no Swift Package, CocoaPods, or Carthage setup by default. Add SnapKit through Swift Package Manager before implementing UI that needs constraints.
- Current test target: none.

## Directory Guide

- `Trily/`: app source, assets, and plist files.
- `Trily/Base.lproj/Main.storyboard`: legacy main storyboard. Do not continue using it as the business UI entry point. When migrating, remove the main storyboard configuration and create the root view controller in `SceneDelegate.swift`.
- `Trily/Base.lproj/LaunchScreen.storyboard`: system launch screen. Do not put business UI here. If a future request requires removing storyboard entirely, update launch-screen configuration at the same time.
- `Trily/Assets.xcassets/`: images, colors, AppIcon, and other assets.
- `Trily/Info.plist`: app runtime configuration. Some Info.plist keys are supplemented by Xcode build settings.
- `Trily.xcodeproj/project.pbxproj`: Xcode project configuration. Modify it only when target membership, build settings, schemes, resources, or similar project configuration truly need changes.

## Development Conventions

- Continue using UIKit, but build all business UI with pure code. Do not add storyboard scenes or depend on Interface Builder outlets/actions.
- When adding view controllers, prefer UIKit naming conventions such as `SomethingViewController.swift`.
- Use `UICollectionView` for every list, grid, horizontal scrolling area, masonry layout, or grouped content. Do not add `UITableView` unless the user explicitly requests it and explains why.
- Prefer `UICollectionViewCompositionalLayout` for collection views. Simple linear lists may use `UICollectionViewFlowLayout`. For complex data updates, prefer diffable data sources.
- Use SnapKit for all view constraints, for example `view.snp.makeConstraints { ... }`. Do not add `NSLayoutConstraint.activate`, Visual Format Language, or storyboard constraints.
- Code related to UI state, UIKit APIs, navigation, constraints, and view hierarchy must run on the main thread or MainActor.
- Default MainActor isolation is enabled. When adding async code, avoid moving UI objects out of the main actor unnecessarily.
- Keep file responsibilities clear. Do not put networking, persistence, or complex business logic directly into `ViewController.swift`.
- Pure-code UI should organize view creation, constraints, and event binding clearly. Split complex pages into custom `UIView`s, child view controllers, or lightweight view models when useful.
- If SnapKit has not been added yet, any task that adds or modifies UI constraints should add the SnapKit dependency first and mention the dependency integration method in the final response.
- Put new assets in `Trily/Assets.xcassets/`. Do not scatter image files directly into source directories unless Xcode resource management truly requires it.
- Do not submit Xcode user-state files such as `*.xcuserstate`, `xcuserdata/`, or local DerivedData.
- Do not casually change the bundle identifier, deployment target, signing settings, or supported-device range. These are release settings unless a task explicitly asks for them.

## Xcode Project Notes

- This project uses file-system-synchronized groups. New Swift files or resources usually only need to be placed under `Trily/` for Xcode to recognize them. If a build does not include them, check target membership or `project.pbxproj`.
- Before manually editing `project.pbxproj`, confirm it is necessary and keep the diff as small as possible.
- If migrating or cleaning up storyboard usage, check `INFOPLIST_KEY_UIMainStoryboardFile`, `UISceneStoryboardFile`, `Info.plist`, and the window initialization logic in `SceneDelegate.swift`.
- Do not create new features through storyboard custom classes, segues, outlets, or actions. Write new navigation and event handling in Swift code.

## Build and Verification

Common build command:

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

To inspect available schemes or destinations:

```sh
xcodebuild -list -project Trily.xcodeproj
xcrun simctl list devices available
```

There is currently no test target, so run at least one build after changes. If a test target is added later, run the matching `xcodebuild test` command first and add the test command to this file.

## Change Workflow

- Before starting, check `git status --short` to understand whether the user has uncommitted changes.
- Do not revert or overwrite changes you did not create.
- Keep code changes small and focused. Avoid unrelated opportunistic refactors.
- When changing UI, check the relationship between Swift code, assets, and constraints.
- When changing plist, build settings, or signing-related configuration, clearly explain the reason and impact in the final response.
- After finishing, run feasible verification commands and report the result. If verification cannot be run, explain why.

## Future Testing Conventions

When a test target is added:

- Put business logic in testable Swift types instead of writing it directly inside view controllers.
- When fixing bugs, prefer adding a test that reproduces the issue before implementing the fix.

## Agent Response Conventions

- Respond to the user in Chinese unless the user explicitly requests another language.
- In summaries, list changed files, verification commands, and results.
- If the work involves iOS version, Xcode version, signing, certificates, physical-device debugging, or other machine-dependent details, state the local environment assumptions.
