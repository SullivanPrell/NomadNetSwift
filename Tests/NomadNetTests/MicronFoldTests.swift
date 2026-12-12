//===----------------------------------------------------------------------===//
// Copyright (c) 2026 NomadNetSwift contributors.
//
// Licensed under the GNU General Public License, version 3 (GPL-3.0). See
// LICENSE in the repository root for the full license text, and NOTICE for
// attribution of the upstream project this file is derived from.
//
// SPDX-License-Identifier: GPL-3.0-only
//===----------------------------------------------------------------------===//

import Testing

@testable import NomadNet

/// Row depths and collapsible sections, against NomadNet 1.5.1's `row_levels`
/// (MicronParser.py:155-157) and `Browser.init_folds` (Browser.py:1139-1146).
@Suite("Micron row depths and fold sections")
struct MicronFoldTests {

  /// Printed by scripts/micron-fold-vectors.py: markup, Python's `row_levels` in row order, and
  /// each collapsible heading's row with the rows it folds.
  static let vectors: [(String, [Int], [Int: Range<Int>])] = [
    ("`+>Open\nx\ny", [1, 1, 1], [0: 1..<3]),
    ("`->Closed\nx\ny", [1, 1, 1], [0: 1..<3]),
    ("`->A\nx\n>B\ny", [1, 1, 1, 1], [0: 1..<2]),
    ("`->A\nx\n>>Deeper\ny\n>C\nz", [1, 1, 2, 2, 1, 1], [0: 1..<4]),
    ("`->>A\nx\n>B\ny", [2, 2, 1, 1], [0: 1..<2]),
    ("`->A\nx\n<y\nz", [1, 1, 0, 0], [0: 1..<2]),
    ("`->A\nx\n<\n\n-\ny", [1, 1, 0, 0, 0], [0: 1..<2]),
    ("`->>A\nx\n>\ny", [2, 2, 1], [0: 1..<2]),
    ("`->A\nx\n`:here\ny\n>B", [1, 1, 1, 1], [0: 1..<3]),
    ("`->A\nx\n`:b\n>B\ny", [1, 1, 1, 1], [0: 1..<2]),
    ("`->A\n`->>B\nx\n>>C\ny\n>D", [1, 2, 2, 2, 2, 1], [0: 1..<5, 1: 2..<3]),
  ]

  /// Python's row index for a node index: anchor markers are not Python rows.
  static func pythonRow(_ node: Int, in page: MicronPage) -> Int {
    page.nodes[..<node].filter {
      if case .anchor = $0 { return false }
      return true
    }.count
  }

  @Test("rowDepths matches Python's row_levels", arguments: vectors.indices)
  func rowDepths(_ index: Int) {
    let (markup, levels, _) = Self.vectors[index]
    let page = MicronParser.parsePage(markup)
    let rows = zip(page.nodes, page.rowDepths).compactMap { node, depth -> Int? in
      if case .anchor = node { return nil }
      return depth
    }
    #expect(page.rowDepths.count == page.nodes.count)
    #expect(rows == levels)
  }

  @Test("foldSection matches Browser.init_folds", arguments: vectors.indices)
  func foldSection(_ index: Int) {
    let (markup, _, sections) = Self.vectors[index]
    let page = MicronParser.parsePage(markup)
    var got: [Int: Range<Int>] = [:]
    for heading in page.collapsibles.keys {
      let section = page.foldSection(of: heading)
      got[Self.pythonRow(heading, in: page)] =
        Self.pythonRow(section.lowerBound, in: page)..<Self.pythonRow(section.upperBound, in: page)
    }
    #expect(got == sections)
  }

  @Test("An anchor marker before the next heading stays out of the folded section")
  func markerBindsWithItsHeading() {
    let page = MicronParser.parsePage("`->A\nx\n`:b\n>B")
    guard case .anchor = page.nodes[2] else {
      Issue.record("expected a marker at 2: \(page.nodes)")
      return
    }
    #expect(page.foldSection(of: 0) == 1..<2)
  }

  /// Markups where an anchor marker precedes a row at another depth than the line before it.
  static let anchorMarkups = [
    "`->A\nx\n`:here\ny\n>B",
    "`->A\nx\n`:b\n>B\ny",
    "x\n`:b\n>>Deeper\ny",
    ">>A\nx\n`:b\n<\ny",
  ]

  @Test("An anchor marker has the depth of the row it binds to", arguments: anchorMarkups)
  func markerDepthIsItsRowDepth(_ markup: String) {
    let page = MicronParser.parsePage(markup)
    var checked = 0
    for (index, node) in page.nodes.enumerated() {
      guard case .anchor(let name) = node, let row = page.anchors[name] else { continue }
      #expect(page.rowDepths[index] == page.rowDepths[row], "marker \(name) in \(page.nodes)")
      checked += 1
    }
    #expect(checked > 0)
  }
}
