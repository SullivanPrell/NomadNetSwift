# Usage

Parse Micron, serve pages, browse a node, and join a chat room.

## Micron markup

Micron is NomadNet's terminal-oriented markup. Parse it to a
`MicronPage`, whose `nodes` your UI renders:

```swift
let page = MicronParser.parsePage("`F00f`!Heading``\nBody text.")
```

<doc:Micron> lists the commands.

Helpers: `MicronParser.stripMicronCodes(_:)` for plain text and
`MicronParser.slugify(_:)` for anchors.

## Hosting a node

`NNNode` serves Micron pages and binary files. Register handlers that generate
content on demand:

```swift
let node = NNNode(name: "My Node")

node.registerPage("/page/index.mu") { requestData in
    Data("`!Hello`` from a Swift node.".utf8)
}
node.registerFile("/file/readme.txt") { _ in
    Data("a downloadable file".utf8)
}
```

`node.announceData()` produces the announce app-data (node name etc.), and
`onPeerConnected` / `onPeerDisconnected` track link peers. Page and file requests
arriving over Reticulum go through `handlePageRequest` / `handleFileRequest`. Your
app creates the node's destination, passes its requests to those two methods, and
announces it so browsers can find it. <doc:Architecture> describes the split.

## Browsing

```swift
let browser = NomadNetBrowser(timeout: 15)
browser.onPageLoaded = { ast, url in /* render the Micron AST */ }
browser.onError      = { message, url in /* show the error */ }

if let url = NomadNetURL.parse("<destination_hash>:/page/index.mu") {
    browser.navigate(to: url)
}
browser.goBack(); browser.goForward(); browser.reload()
```

`NomadNetURL` parses the `<destination_hash>:<path>` address format.
`navigate(to:fields:)` sends form fields with the request.

`NomadNetBrowser` doesn't open links itself. Subclass it, send the request in
`performRequest(_:fields:)`, and pass the reply to `handleResponse(_:url:)`.

## RRC

RRC (Reticulum Relay Chat) is a real-time text chat protocol. The client
joins rooms on RRC hubs, each addressed by a Reticulum destination hash.

```swift
let manager = RRCManager(identity: identity, storagePath: storageURL, nickname: "Alice")
manager.onMessageCallback = { hub, message in print(message.text) }

let hub = manager.addHub(hash: hubHash)
hub.connect()
```

`connect()` returns before the link is up, and `onChangeCallback` runs when the hub's
`status` changes. Once it's `.connected`, join a room and send:

```swift
try hub.joinRoom("lobby")
try hub.sendMessage(room: "lobby", text: "Hello")
```

An app that already has a type for its identity and
settings can conform it to `NomadNetworkAppProtocol` and use `RRCManager(app:)`.

## Interop

NomadNetSwift is a translation of Python NomadNet and follows its protocol, so a
Swift browser can load pages from a Python node (and the reverse). Python NomadNet is
the authority. Where the two disagree, the Swift port has the bug. For testing against Python, see
ReticulumSwift's
[interoperability guide](https://github.com/SullivanPrell/ReticulumSwift/blob/main/Sources/ReticulumSwift/ReticulumSwift.docc/Interoperability.md).
The upstream [NomadNet](https://github.com/markqvist/NomadNet) project documents Micron
itself.
