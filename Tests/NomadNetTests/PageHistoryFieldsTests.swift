//===----------------------------------------------------------------------===//
// Copyright (c) 2026 NomadNetSwift contributors.
//
// Licensed under the GNU General Public License, version 3 (GPL-3.0). See
// LICENSE in the repository root for the full license text, and NOTICE for
// attribution of the upstream project this file is derived from.
//
// SPDX-License-Identifier: GPL-3.0-only
//===----------------------------------------------------------------------===//

import Foundation
import Testing

@testable import NomadNet

/// The form fields of a request stay with its history entry (`Browser.py:1646-1674`).
@Suite("Browser history fields")
struct PageHistoryFieldsTests {

  private final class RecordingBrowser: NomadNetBrowser, @unchecked Sendable {
    var requests: [(path: String, fields: [String: String])] = []
    override func performRequest(_ url: NomadNetURL, fields: [String: String]) {
      requests.append((url.path, fields))
    }
  }

  private let hash = "abc123def456789012abcdef01234567"

  private func url(_ path: String) throws -> NomadNetURL {
    try #require(NomadNetURL.parse("\(hash):\(path)"))
  }

  @Test("Back, forward and reload send the fields the page was requested with")
  func historyResendsFields() throws {
    let browser = RecordingBrowser()
    browser.navigate(to: try url("/page/search.mu"), fields: ["q": "mesh"])
    browser.navigate(to: try url("/page/post.mu"), fields: ["body": "hi"])
    browser.reload()
    browser.goBack()
    browser.reload()
    browser.goForward()
    #expect(
      browser.requests.map(\.fields) == [
        ["q": "mesh"], ["body": "hi"], ["body": "hi"], ["q": "mesh"], ["q": "mesh"],
        ["body": "hi"],
      ])
  }

  @Test("A page opened after going back drops the fields of the pages it replaces")
  func pushTruncatesFields() throws {
    let browser = RecordingBrowser()
    browser.navigate(to: try url("/page/a.mu"), fields: ["a": "1"])
    browser.navigate(to: try url("/page/b.mu"), fields: ["b": "2"])
    browser.goBack()
    browser.navigate(to: try url("/page/c.mu"))
    browser.goBack()
    browser.goForward()
    #expect(
      browser.requests.map(\.fields) == [["a": "1"], ["b": "2"], ["a": "1"], [:], ["a": "1"], [:]])
  }

  @Test(
    "A malformed URL is refused",
    arguments: [
      "abc123def456789012abcdef01234567:/page/a.mu:b",
      "+b+1+3+e+4+6+8+0+2+b+d+f+1+3+5+7",
    ])
  func malformedURL(text: String) {
    #expect(NomadNetURL.parse(text) == nil)
  }

  @Test("A partial takes the colors of the page it's on, not its own")
  func partialInheritsPageColors() {
    let page = MicronParser.parsePage("#!fg=f00\n#!bg=00f\ntext")
    let partial = MicronParser.parsePage("#!fg=0f0\npart", inheritingColorsFrom: page)
    #expect(partial.foregroundColor == .rgb3(r: 15, g: 0, b: 0))
    #expect(partial.backgroundColor == .rgb3(r: 0, g: 0, b: 15))
    #expect(partial.nodes == MicronParser.parsePage("#!fg=f00\n#!bg=00f\npart").nodes)
  }
}
