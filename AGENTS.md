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

- Read-only mode is permanent: `AppConfiguration.isReadOnlyMode = true`. The server (`100.workout.su`) closed all social APIs; never re-enable network or auth flows. Offline login (`AuthHelper`) is the single sanctioned exception and is NOT a precedent for new auth/network flows.
- Offline-first is mandatory: all data is persisted locally in SwiftData (no network layer).
- Single-user model: one active user at a time; logout clears all user data.
- No sync state in models: never add sync flags or server-sync semantics; `shouldDelete` stays a soft-delete flag only.

## Source of Truth for Rules

- Project rules: `.agents/rules/` (MDC files with `alwaysApply: true` contain mandatory conventions; auto-load into agent context via the root `opencode.json` → `instructions`).
- Swift standards canon — my-tools: `.swiftlint.yml` and `.swiftformat` are generated copies synced from my-tools (`sync-swiftlint-for-petprojects` / `sync-swiftformat-for-petprojects`) — never hand-edit them. The deterministic Swift conventions (view fragments in `private extension <PrimaryType>`, one primary type per file, var→let preference) come from the same canon and are enforced by `make check-standards` / `make check-ios`.
- Skills: `.agents/skills/` — load the relevant one before working in its area:
  - `testing` — writing/running unit & watch tests, mocks, xcode MCP test workflow, manual mobile-mcp checks;
  - `localization` / `logs-language` / `documentation` / `do_this_work_only` — per their descriptions;
  - `openspec*` — spec-driven changes workflow.
- Contributor guide: `.github/CONTRIBUTING.md`.
- Feature docs in `docs/` (feature-map, workout screens, progress, calendar-extension, ui-tests-and-screenshots, deployment) — read the relevant one before major edits.

## Build/Lint/Format Commands

- Builds and tests — via **xcode MCP** (`BuildProject`, `RunAllTests`, `RunSomeTests` with `targetName` + `testIdentifier`). An MCP call error is NOT a reason for fallback — fix the command and retry. Do not run tests with shell `xcodebuild`.
- In every xcode MCP call pass `workspaceIdentifier` explicitly — the `workspace-…` ID from `XcodeListWorkspaces`. Without it the call fails when several projects are open, and a guessed ID may switch schemes in another project. These two rules are enforced by the ZCode hook (`scripts/zcode_tool_guard.py`).
- `make setup` - Install all tools (Homebrew, rbenv, Ruby, bundler, fastlane, swiftformat, swiftlint).
- `make format` - Format Swift code with swiftformat + markdown files with markdownlint.
- `make check` - Read-only checks (fixes nothing): `swiftformat --lint .`, `swiftlint lint --strict --quiet`, `markdownlint --dot "**/*.md"`, `make test_scripts`, `make check_localization` (scripts/check_localization.py), `make check-standards`, `make check-ios`. A missing tool exits with error — the message depends on the tool: swiftformat/swiftlint/markdownlint print «Запусти make setup», my-tools (`check-standards`/`check-ios`) print «Установи my-tools (install.sh)».
- `make check-standards` - Swift structure standards (my-tools `check-swift-standards-for-petprojects --repo .`): one primary type per file, view fragments in `private extension`, placement. Without my-tools it fails with «установи my-tools (install.sh)».
- `make check-ios` - Does a clean Release build of scheme `SwiftUI-SotkaApp` for an iOS simulator and runs the var→let audit and the compiler-warnings gate over the build log (my-tools `check-var-let-for-petprojects`, `check-compiler-warnings-for-petprojects`); fails on unmutated `var` findings, any compiler warning or build errors. This make target is the only sanctioned shell-`xcodebuild` use.
- Git hooks are hard gates: `pre-commit` runs swiftlint (`--strict`), `swiftformat --lint` and `check-swift-standards-for-petprojects --files` on staged `*.swift` plus markdownlint on staged `*.md`; `pre-push` gates by the push range: `*.swift` — swiftlint (`--strict`), `swiftformat --lint` and `check-swift-standards-for-petprojects`; `*.md` — `markdownlint --dot "**/*.md"`; `scripts/`/`Makefile` — `make test_scripts`. A missing lint tool fails the hook — no skip; a missing my-tools binary only warns (public clones stay committable).
- swiftlint gates staged `*.swift` in the pre-commit hook (`--strict`): violations fail the commit — fix them (`swiftlint --fix <files>` or manually) and commit again; do not bypass the hook. Formatting rules are disabled in `.swiftlint.yml` on purpose (swiftformat owns formatting).
- Watch tests run through xcode MCP too: switch scheme to `SotkaWatch Watch AppTests` (`XcodeSwitchScheme`, test plan `SotkaWatch-UnitTests`) and run via `RunSomeTests`/`RunAllTests`; only for watch-target changes.
- `make testflight` - Build, sign and upload the current build to TestFlight via fastlane.
- `make` output is condensed by rtk — use `rtk proxy <cmd>` to see full output instead of rerunning.

## Release to TestFlight

- Release pipeline: `fastlane/Fastfile` + shared module `fastlane_common.rb` (repo `ios-fastlane-secrets`); details in `docs/deployment.md`.
- After adding a capability (HealthKit, push, app groups, watch) to any target, re-run `match --force` for that bundle ID — profiles in the match repo are generated from the entitlements at match time and stay stale otherwise. Symptom: `Provisioning profile "match AppStore …" doesn't include the <capability> capability`.
- App Store validation requires BOTH `NSHealthUpdateUsageDescription` and `NSHealthShareUsageDescription` in the watch app's Info.plist (even when the app only writes workouts). Set them via `INFOPLIST_KEY_*` build settings and localize in `InfoPlist.xcstrings`.

## Tests

All test conventions, frameworks, run workflow and gotchas live in the `testing` skill (`.agents/skills/testing/`) and in `.agents/rules/test-execution.md` + `test-driven-development.md` — load them, do not restate them here.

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
- Parameterized view fragments: function with `make` prefix and `View` suffix (e.g., `func makeIconButtonView(for type: IconType) -> some View`). A `func` without parameters must be a `var` instead.
- Use `@ViewBuilder` only for real conditional/multi-view composition, NOT for simple containers (VStack, HStack).
- Keep one primary type per file; view fragments live in a `private extension <PrimaryType>` in the same file — both enforced by `make check-standards`.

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
- Services are assembled in `SwiftUISotkaApp.init` and injected with `.environment(...)`.

## Imports, Types, and Concurrency

- Prefer protocol types for dependencies.
- Mark UI/stateful domain objects with `@MainActor`.
- Adopt `Sendable` where cross-concurrency usage is expected.

## Error Handling and Logging

- Use `OSLog` (`Logger`) for operational logs and diagnostics.
- No TODO comments as substitute for logging/tracking.
- Surface recoverable errors gracefully (alerts, state updates).
- Fail fast only for unrecoverable startup conditions.
- Error messages must be actionable with context (entity/day/id).

## Code Guidelines

- Use modern SwiftUI + SwiftData + Observation stack.
- Never use UIKit/Core Data unless SwiftUI cannot implement required functionality.
- No force unwrapping (`!`) in production or tests — проверяется линтом (`force_unwrapping`, `make check`); в тестах — `try #require(optional)`.
- Never leave unused code after refactoring.
- Never add code without explicit request.
- Test offline functionality for every feature.

## Agent Workflow Checklist

1. Read the relevant skill, rule and `docs/` doc before working in an area.
2. Make smallest safe change set; avoid unrelated refactors.
3. Build+test via xcode MCP (details above and in `testing` skill); an MCP call error — fix the command and retry, no fallback.
4. Run `make format` after code changes.
5. Acceptance gate: `make check` clean, build and tests green (via xcode MCP).

## Practical File Pointers

- SwiftFormat config: `.swiftformat`; SwiftLint config: `.swiftlint.yml`
- App entry: `SwiftUI-SotkaApp/SwiftUISotkaApp.swift`
