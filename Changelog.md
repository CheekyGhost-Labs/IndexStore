# Changelog

All notable changes to this project will be documented in this file.

## [4.0.0] - Unreleased

### Changed

- **Breaking:** Renamed the module, product and target from `IndexStore` to `IndexStoreKit` to avoid clashing with the `IndexStore` library added in indexstore-db `swift-6.4.0-RELEASE`. The `IndexStore` class keeps its name; update imports to `import IndexStoreKit` and products to `.product(name: "IndexStoreKit", package: "IndexStore")`
- **Breaking:** `IndexStoreDB` is now imported `internal`, so its types are no longer part of the public API. The following are now internal:
  - `IndexStore.sourceSymbolFromOccurrence(_:recursiveSearchConfig:)`, `resolveParentForOccurrence(_:recursiveSearchConfig:)` and `resolveInheritanceForOccurrence(_:recursiveSearchConfig:)`
  - `SourceKind.init(symbolKind:)` and `SourceKind.indexSymbolKind`
  - `SourceLocation.init(symbol:)`
  - `Workspace.index`, `Workspace.delegate` and the `Workspace` initializers
- **Breaking:** Requires Swift 6.2+ tools and macOS 14
- Updated indexstore-db to `swift-6.4.3-RELEASE`
- Removed the `swift-tools-support-core` dependency
- Removed the retroactive `Hashable` conformances on `SymbolOccurrence`, `SymbolLocation` and `SymbolRelation`

### Fixed

- Default index store path now resolves the swift-build build system location (`.build/out`) used by `swift build` in Swift 6.4+, falling back to `.build/debug/index/store`
- Unit test detection now recognises `swift test` runs on Swift 6.4+, which no longer set `XCTestConfigurationFilePath`
- Xcode index store resolution now falls back to a sibling DerivedData folder sharing the same workspace hash when the folder derived from the build products has no index units (Xcode can split builds and the index across `<directory>-<hash>` and `<package>-<hash>` when a package's name differs from its directory name)

## [3.4.0] - 24-07-2026

### Added

- `listenToUnitEvents` property on `IndexStore.Configuration` to control whether the underlying `IndexStoreDB` listens to unit events
- `TrackedUnit` type pairing a `UnitInfo` with its processing `Status` and last status change timestamp
- `UnitInfo.Status` enum (`.outOfDate`, `.processing`, `.processed`) for tracked unit lifecycle
- `hasOutOfDateUnits`, `outOfDateUnits`, and `trackedUnits` properties on `IndexStore`
- `processOutOfDateUnits(_:)` and `processOutOfDateUnits()` methods on `IndexStore` for re-processing stale units
- `clearProcessedUnits()`, `clearAllTrackedUnits()`, and `clearLastOutOfDateUnitStatus()` methods on `IndexStore`
- `processUnitsForOutputPathsAndWait(_:)` public method on `IndexStore`
- `indexStore(_:didProcessOutOfDateUnit:)` delegate method on `IndexStoreDelegate` (with default empty implementation)
- `enableOutOfDateFileWatching` property on `IndexStore.Configuration`

### Changed

- `Workspace` now gates `listenToUnitEvents` with the resolved `isRunningUnitTests` check, ensuring it is always `false` during test runs
- Dropped Swift 5.8 and 5.9 support
- Privacy manifest aligned with latest guidelines

## [3.3.0] - 03-04-2025

- Adding processing status delegation and auto-load opt-ins
- Add recursive search controls/strategies for parent and inheritance lookups

## [3.2.0] - 03-04-2025

- Bumping swift tools 6.x package to use IndexStoreDB dependency at tag "swift-6.1-RELEASE"

### Fixed

- Added missing compatability commits for swift 5.8, 5.9, and 5.10
- Added modern SPM unit test runners
- Removed xcode-driven tests

## [3.0.1] - 2024-01-11

### Fixed

- Added missing compatability commits for swift 5.8, 5.9, and 5.10
- Added modern SPM unit test runners
- Removed xcode-driven tests

## [3.0.0] - 2024-01-11

### Added

- Explicit Swift 6 language mode support
- Dropped swift 5.5->5.7


## [2.0.1] - 2023-03-12

### Added

- Added privacy manifest
- Updated to release 5.9.1 of IndexStoreDB
- Hardened querying logic where relevant


## [2.0.0] - 2023-12-08

### Added

- Added support for symbol occurrence querying
- Added support for related symbol occurrence querying
- Hardened querying logic where relevant

### Added

- Added support for Swift 5.6
- Added support for Swift 5.5

## [1.0.1] - 2023-05-03

### Added

- Added support for Swift 5.6
- Added support for Swift 5.5

### Changed

- Improved accuracy of inheritance resolving

## [1.0.0] - 2023-05-01

- Initial Release