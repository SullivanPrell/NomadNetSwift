# Architecture

How the package is organized, and where to make a change.

## Source map

| File in `Sources/NomadNet` | Contents |
|------|----------|
| `MicronParser.swift` | ``MicronParser``: markup to nodes |
| `MicronNode.swift` | The node, span, style, field, link, and image types |
| `NNNode.swift` | ``NNNode``: serving pages and files |
| `NomadNetBrowser.swift` | ``NomadNetBrowser``: requests, responses, and form fields |
| `NomadNetURL.swift` | ``NomadNetURL``: the `<destination_hash>:<path>` address format |
| `PageHistory.swift` | ``PageHistory``: back and forward |
| `RRC.swift` | ``RRC`` wire format, ``RRCHub``, and ``RRCManager`` |
| `CBOR.swift` | ``CBOR``: the encoding RRC uses on the wire |
| `NomadNetUtil.swift` | ``NomadNetUtil``: cleaning names and markup from peers |
| `DeprecatedNames.swift` | Old names that forward to the current ones |

## The app supplies the network

``NNNode`` and ``NomadNetBrowser`` hold the page logic but open no links. The app
connects them to ReticulumSwift:

- For a node, the app creates the `nomadnetwork.node` destination and passes its
  requests to ``NNNode/handlePageRequest(path:requestData:)`` and
  ``NNNode/handleFileRequest(path:requestData:)``.
- For a browser, the app subclasses ``NomadNetBrowser``, sends the request in
  ``NomadNetBrowser/performRequest(_:fields:)``, and hands the reply to
  ``NomadNetBrowser/handleResponse(_:url:)``.

``RRCHub`` opens its own link to the hub.

## Micron parsing

The parser follows Python's state machine and works on Unicode scalars, because
Python indexes strings by code point. A Swift `Character` can span several, so
using one would move the parser out of step with Python.

## Threads and locks

Link callbacks arrive on ReticulumSwift's threads. ``RRCHub`` and ``RRCManager``
guard their tables with `lock`. A name that starts with `unsafe` is only for code
that already holds the lock. Don't call a callback while you hold one.

## Mapping to Python

Python's `snake_case` names become `camelCase`. Doc comments cite the Python line
they translate.

| Swift | Python `nomadnet` |
|-------|-------------------|
| ``MicronParser`` | `ui/textui/MicronParser.py` |
| ``NomadNetBrowser``, ``NomadNetURL`` | `ui/textui/Browser.py` |
| ``NNNode`` | `Node.py` |
| ``RRCHub``, ``RRCManager`` | `RRC.py` |

## Common changes

| To | Change | Test in |
|----|--------|---------|
| Add a Micron tag | ``MicronParser``, and ``MicronNode`` or ``MicronStyle`` | `MicronParserTests` |
| Change how addresses parse | ``NomadNetURL`` | `BrowserTests` |
| Change how a page is served | ``NNNode`` | `NNNodeTests` |
| Handle a new RRC message | ``RRC/MessageType`` and ``RRCHub/onPacket(_:)`` | `RRCHubTests` |
| Change how text from peers is cleaned | ``NomadNetUtil`` | `NomadNetUtilTests` |
