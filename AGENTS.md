# AGENTS Guide for SwiftUI-SotkaApp

This file is for coding agents working in this repository.
Follow these repo-specific conventions and commands.

## Project Snapshot

- Platform: iOS 17+ and watchOS app (SwiftUI, SwiftData, Observation).
- Main app target: `SwiftUI-SotkaApp`.
- iOS unit test target: `SwiftUI-SotkaAppTests`.
- iOS UI test target: `SwiftUI-SotkaAppUITests`.
- Watch app target: `SotkaWatch Watch App`.
- Watch unit test target: `SotkaWatch Watch AppTests`.
- Build system: Xcode project (`SwiftUI-SotkaApp.xcodeproj`).
- Package dependencies: local Swift packages in `SwiftUI-SotkaApp/Libraries/`.

## Hard Constraints (do not violate)

- Read-only mode is permanent: `AppConfiguration.isReadOnlyMode = true` — never re-enable network or auth.
- Offline-first is mandatory: all data is persisted locally in SwiftData (no network layer).
- Single-user model: one active user at a time; logout clears all user data.
- No sync state in models: never add sync flags or server-sync semantics; `shouldDelete` stays a soft-delete flag only.

## Source of Truth for Rules

- Primary contributor rules: `.github/CONTRIBUTING.md`.
- Project rules: `.agents/rules/` (MDC files with `alwaysApply: true` contain mandatory conventions). These files auto-load into agent context via the root `opencode.json` → `instructions`.

## Build/Lint/Format Commands

- Primary path (preferred): use `xcode` MCP tools for build/test/run.
- Fallback path: use Makefile commands only when MCP/plugin tools are unavailable.
- `make setup` - Install all tools (Homebrew, rbenv, Ruby, bundler, fastlane, swiftformat, swiftlint).
- `make format` - Format Swift code with swiftformat + markdown files with markdownlint.
- swiftlint gates staged `*.swift` in the pre-commit hook (`--strict`): violations fail the commit — fix them (`swiftlint --fix <files>` or manually) and commit again; do not bypass the hook. Formatting rules are disabled in `.swiftlint.yml` on purpose (swiftformat owns formatting).
- `make build` - Build iOS project for simulator from `IOS_SIM_DEST` (default: iPhone 17, latest installed iOS runtime) (fallback).
- `make test` - Run all iOS unit tests (fallback).
- `make test_watch` - Run all watchOS unit tests on simulator from `WATCH_SIM_DEST` (default: Apple Watch Ultra 4 (49mm), latest installed watchOS runtime) (fallback).
- `make testflight` - Build, sign and upload the current build to TestFlight via fastlane.
- `make` output is condensed by rtk — use `rtk proxy <cmd>` to see full output instead of rerunning.

## Release to TestFlight

- Release pipeline: `fastlane/Fastfile` + shared module `fastlane_common.rb` (repo `ios-fastlane-secrets`); details in `docs/deployment.md`.
- After adding a capability (HealthKit, push, app groups, watch) to any target, re-run `match --force` for that bundle ID — profiles in the match repo are generated from the entitlements at match time and stay stale otherwise. Symptom: `Provisioning profile "match AppStore …" doesn't include the <capability> capability`.
- App Store validation requires BOTH `NSHealthUpdateUsageDescription` and `NSHealthShareUsageDescription` in the watch app's Info.plist (even when the app only writes workouts). Set them via `INFOPLIST_KEY_*` build settings and localize in `InfoPlist.xcstrings`.

## Read-Only Mode

- The app is permanently in read-only mode: `AppConfiguration.isReadOnlyMode = true`.
- The server (`100.workout.su`) closed all social APIs. Auth, sync, and network requests are unavailable.
- All users behave as offline-only.
- Do not re-enable network features or auth flows without explicit request.
- Offline login (`AuthHelper`) is the single sanctioned exception and is NOT a precedent for new auth/network flows.

## Test Strategy and Framework Conventions

- Unit tests use Swift Testing (`import Testing`, `@Test`, `#expect`, `#require`).
- UI tests use XCTest and launch app with argument `UITest`.
- DEBUG-only UI-test bootstrapping in `SwiftUI_SotkaAppApp`: `ScreenshotDemoData` seed + offline login.
- Prefer deterministic tests with in-memory `ModelContainer` for SwiftData.
- Use mocks from `SwiftUI-SotkaAppTests/Mocks/` for service isolation.
- TDD: Red-Green-Refactor cycle. Write tests before implementation.
- Test run/report rules and gotchas: see `.agents/rules/test-execution.mdc`.

## Swift Style Rules (swiftformat)

Key `.swiftformat` settings applied by `make format`:

- Semicolons: never
- Commas: inline
- Trailing commas: never
- Max line width: 140
- Wrap arguments/parameters/collections: before-first
- Type inferred redundancy removal enabled
- Sort imports enabled
- No redundant `self` in init-only contexts

## SwiftUI View Conventions

- Parameterless view fragments: computed property with `View` suffix (e.g., `var emptyStateView: some View`).
- Parameterized view fragments: function with `make` prefix (e.g., `func makeIconButton(for type: IconType) -> some View`).
- Use `@ViewBuilder` only for real conditional/multi-view composition, NOT for simple containers (VStack, HStack).
- Keep one primary component per file.

## Naming Conventions

- ViewModels: `...ViewModel` with `@Observable`
- Services: `...Service` or `...Manager`
- Protocols: `...Protocol` or gerund (e.g., `WCSessionProtocol`, `ReviewEventReporting`)
- SwiftData models: PascalCase without suffix
- Domain terms: `DayActivity`, `UserProgress`
- Russian-localized strings: in String Catalogs (`.xcstrings`), NOT hardcoded

## Architecture and Design

- MVVM with `@Observable` view models/services.
- Modular structure: `Screens`, `Services`, `Models`, `Extensions`, `PreviewContent`.
- Dependency injection via SwiftUI `Environment` (services are `@Observable` classes) and init parameters.
- Services are assembled in `SwiftUI_SotkaAppApp.init` and injected with `.environment(...)`.

## Imports, Types, and Concurrency

- Prefer protocol types for dependencies.
- Mark UI/stateful domain objects with `@MainActor`.
- Adopt `Sendable` where cross-concurrency usage is expected.
- No force unwrapping (`!`) in production or tests. Use `try #require(optional)` in tests.

## Error Handling and Logging

- Use `OSLog` (`Logger`) for operational logs and diagnostics.
- No TODO comments as substitute for logging/tracking.
- Surface recoverable errors gracefully (alerts, state updates).
- Fail fast only for unrecoverable startup conditions.
- Error messages must be actionable with context (entity/day/id).

## Code Guidelines

- Use modern SwiftUI + SwiftData + Observation stack.
- Never use UIKit/Core Data unless SwiftUI cannot implement required functionality.
- Never leave unused code after refactoring.
- Never add code without explicit request.
- Test offline functionality for every feature.

## Agent Workflow Checklist

1. Read relevant docs in `docs/` before major edits.
2. Make smallest safe change set; avoid unrelated refactors.
3. Run `xcode` MCP build+tests first; if unavailable, use Makefile commands.
4. Run `make format` after code changes.
5. For broad changes, run full test plans.
6. If touching UI test flows, validate launch argument `UITest` assumptions.

## Practical File Pointers

- SwiftFormat config: `.swiftformat`
- SwiftLint config: `.swiftlint.yml`
- Build/test automation: `Makefile`
- Contributor guide: `.github/CONTRIBUTING.md`
- Project rules: `.agents/rules/*.mdc`
- App entry: `SwiftUI-SotkaApp/SwiftUI_SotkaAppApp.swift`
- iOS test plan: `SwiftUI-SotkaAppTests/SwiftUI-SotkaAppTests.xctestplan`
- UI test plan: `SwiftUI-SotkaAppUITests/SwiftUI-SotkaAppUITests.xctestplan`
- Watch test plan: `SotkaWatch Watch AppTests/SotkaWatch-UnitTests.xctestplan`
