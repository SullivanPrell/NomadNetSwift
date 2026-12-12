# Building NomadNetSwift

NomadNetSwift is a standard Swift package. Build and test it with Swift Package Manager (SwiftPM).

## Prerequisites

- Swift 6.2 or later (Xcode 26 or later)
- macOS (for full platform support)

## Build commands

For a debug build:

```bash
swift build
```

For an optimized release build:

```bash
swift build -c release
```

## Running tests

To run all tests:

```bash
swift test
```

To run a specific test target:

```bash
swift test --filter NomadNetTests
```

## Project cleanup

To clear the build artifacts and start fresh:

```bash
swift package clean
swift package reset
```

## Dependencies

This package depends on `ReticulumSwift`, which it resolves from the published GitHub release by default. To build against a ReticulumSwift checkout in the sibling directory instead, set `RETICULUM_LOCAL_DEPS`:

```bash
RETICULUM_LOCAL_DEPS=1 swift build
```

## Integration

To use NomadNetSwift in another Swift project, add it to your `Package.swift` dependencies:

```swift
dependencies: [
    .package(path: "path/to/NomadNetSwift")
]
```
