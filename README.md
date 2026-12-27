# NomadNetSwift

> **Reticulum and Nomad Network are the work of [Mark Qvist](https://github.com/markqvist).**
> NomadNetSwift is a community translation of his Python NomadNet
> implementation into Swift. It isn't an official Reticulum project or a
> clean-room implementation. The canonical project and reference implementation
> live at [github.com/markqvist/NomadNet](https://github.com/markqvist/NomadNet),
> part of the broader [Reticulum](https://github.com/markqvist/Reticulum)
> network created by Mark Qvist. Start there to learn the protocol itself. See
> [Provenance](#provenance).

A Swift port of [NomadNet](https://github.com/markqvist/NomadNet) (Nomad
Network): pages and services carried over Reticulum, with end-to-end
encryption and no central server.

[![Platforms](https://img.shields.io/badge/platforms-iOS%2018%2B%20%7C%20macOS%2015%2B-blue)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-6.2-orange)](https://swift.org)
[![CI](https://github.com/SullivanPrell/NomadNetSwift/actions/workflows/ci.yml/badge.svg)](https://github.com/SullivanPrell/NomadNetSwift/actions/workflows/ci.yml)
[![Coverage](https://img.shields.io/badge/coverage-83%25-brightgreen)](#run-the-tests)
[![License](https://img.shields.io/badge/license-GPL--3.0-blue)](LICENSE)

Nomad Network runs a web of pages and files entirely over Reticulum. Nodes host
pages written in Micron markup and serve files, and clients browse them by
cryptographic address. It works over any Reticulum interface, including LoRa
and packet radio, and needs no DNS.

NomadNetSwift translates that into Swift: a Micron parser, a node that serves
pages and files, a browser, and an RRC (Reticulum Relay Chat) client. In the
interoperability suite, a Swift client browses a Python node and the reverse.

This is part of the
[ReticulumSwift stack](https://github.com/SullivanPrell/ReticulumSwift#the-reticulumswift-stack).

## Status

NomadNetSwift is **experimental**. It tracks Python NomadNet 1.5.2 and covers
Micron markup, the browser, the node (`NNNode`), and the RRC client. The Python
implementation is the authority on how NomadNet behaves. Where this port
differs from it, the port is wrong. Unit tests cover about 83% of lines.

## Requirements

- Swift 6.2+ (Xcode 26+), iOS 18+ / macOS 15+
- Depends on [ReticulumSwift](https://github.com/SullivanPrell/ReticulumSwift)
  1.34.1+

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/SullivanPrell/NomadNetSwift.git", from: "1.0.0")
],
targets: [
    .target(name: "MyApp", dependencies: [.product(name: "NomadNet", package: "NomadNetSwift")])
]
```

## Get started

### Host a page

```swift
import NomadNet

let node = NNNode(name: "My Node")
node.registerPage("/page/index.mu") { _ in
    // Micron markup: `F00f sets a foreground colour, `! toggles bold, `` resets.
    Data("""
    `F00f`!Welcome``
    This page is served over Reticulum.
    """.utf8)
}
```

### Browse a page

```swift
let browser = NomadNetBrowser()
browser.onPageLoaded = { nodes, url in
    // `nodes` is the parsed Micron AST, ready to render
}
browser.onError = { message, url in /* handle failure */ }

if let url = NomadNetURL.parse("<destination_hash>:/page/index.mu") {
    browser.navigate(to: url)        // goBack() / goForward() / reload() also available
}
```

### Parse Micron directly

```swift
let page = MicronParser.parsePage("`!bold`f normal `*italic`f")
```

The [usage guide](Sources/NomadNet/NomadNet.docc/Usage.md) covers Micron markup,
serving files, and RRC.

## Documentation

The code wiki is a DocC catalog. Read it on GitHub, or run `make docs` and open
`.build/docs/NomadNet.doccarchive` in Xcode to browse it with the API reference.

- [Usage](Sources/NomadNet/NomadNet.docc/Usage.md): Micron, nodes, browser, RRC
- [Micron markup](Sources/NomadNet/NomadNet.docc/Micron.md): the commands
- [Architecture](Sources/NomadNet/NomadNet.docc/Architecture.md): source map,
  locks, and where to make a change
- [CONTRIBUTING.md](CONTRIBUTING.md): development workflow and conventions

## Run the tests

```sh
swift test
RETICULUM_LOCAL_DEPS=1 swift test     # develop against a sibling ReticulumSwift checkout
```

## Contact

Report bugs and request features in
[GitHub issues](https://github.com/SullivanPrell/NomadNetSwift/issues).

## Provenance

NomadNetSwift is a translation of the Python NomadNet implementation, not an
independent or clean-room implementation of the protocol. Its authors wrote it
from the Python source. Types, functions, constants, and control flow mirror
their Python counterparts, and doc comments in most files in `Sources/` cite
the Python file, function, or line each part translates. That makes
NomadNetSwift a derivative work of NomadNet. See [NOTICE](NOTICE).

Its authors wrote most of the code with machine assistance (Claude Code).
Commits made that way carry a `Co-Authored-By: Claude` trailer.

## License

NomadNet is licensed under the GNU General Public License, version 3
(GPL-3.0), not the Reticulum License that RNS and LXMF use. As a derivative
work, NomadNetSwift uses the same license. See [LICENSE](LICENSE).
NomadNetSwift is a derivative work of
[NomadNet](https://github.com/markqvist/NomadNet) by Mark Qvist, as
[Provenance](#provenance) describes. See [NOTICE](NOTICE).
