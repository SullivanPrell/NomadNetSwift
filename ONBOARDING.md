# Onboarding guide: NomadNetSwift

## Overview
NomadNetSwift is a Swift translation of the Python Nomad Network implementation, running over Reticulum. It builds and browses pages and services over the mesh, with end-to-end encryption and no central server. It isn't a clean-room implementation: the code follows the Python source closely and cites it throughout, and the Python implementation is the authority on protocol behavior.

## Tech stack
| Layer | Technology | Version |
|-------|-----------|---------|
| Language | Swift | 5.9+ |
| Platforms | iOS / macOS | iOS 18+ / macOS 15+ |
| Protocol | Reticulum | via ReticulumSwift |
| Markup | Micron | Native Parser |

## Architecture
NomadNetSwift is a Swift package with two main parts, a node and a browser.

### Node (server): `NNNode.swift`
Serves Micron pages and binary files. It routes requests to handlers, and follows the Python reference implementation for job intervals and announces.

### Browser (client): `NomadNetBrowser.swift`
Requests content from nodes, manages page history, and resolves URLs via `NomadNetURL`.

### Core components
- `MicronParser`: a state machine that converts Micron markup text into an AST of `MicronNode` and `MicronSpan` elements.
- `NomadNetURL`: parses the `<destination_hash>:<path>` format used in Nomad Network.
- RRC (Reticulum Relay Chat): the client for real-time chat rooms hosted on RRC hubs.

## Entry points
- To host a NomadNet site, start with `Sources/NomadNet/NNNode.swift`.
- To fetch and navigate content, start with `Sources/NomadNet/NomadNetBrowser.swift`.
- To render NomadNet pages, start with `Sources/NomadNet/MicronParser.swift`.

## Directory map
- `Sources/NomadNet/`: core protocol and parsing logic.
- `Tests/NomadNetTests/`: unit tests for all components.

## Conventions
- Doc comments name the Python file and function each part translates (for example, `Node.py` or `MicronParser.py`). New code does the same.
- Types use PascalCase and members use camelCase, as is standard in Swift.
- Every major component has a corresponding `[Component]Tests.swift` file. Use `swift test` to run the suite.

## Common tasks
- Run the tests: `swift test`
- Build the package: `swift build`
- Add a feature: match the Python reference logic, and add tests in `Tests/NomadNetTests/`.

## Where to look
| Goal | Look at |
|--------------|-----------|
| Change how URLs are parsed | `Sources/NomadNet/NomadNetURL.swift` |
| Add a new Micron markup tag | `Sources/NomadNet/MicronParser.swift` |
| Modify server announce logic | `Sources/NomadNet/NNNode.swift` |
| Fix browser history issues | `Sources/NomadNet/PageHistory.swift` |
