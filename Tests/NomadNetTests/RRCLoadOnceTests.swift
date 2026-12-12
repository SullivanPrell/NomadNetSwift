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
import ReticulumSwift
import Testing

@testable import NomadNet

/// Loading hub settings runs once, however many threads ask.
///
/// `load` tested `loaded` and set it in separate accesses, so concurrent callers could each
/// pass the guard and add every stored hub, and `addHub` checks for a duplicate in one lock
/// acquisition and appends in another.
@Suite("RRC hub settings load once")
struct RRCLoadOnceTests {

  @Test("Concurrent adds of one hub add it once")
  func concurrentAddsAddOnce() {
    for _ in 0..<50 {
      let manager = RRCManager(identity: Identity())
      DispatchQueue.concurrentPerform(iterations: 8) { _ in
        _ = manager.addHub(hash: Data(repeating: 0x5A, count: 16))
      }
      #expect(manager.hubs.count == 1)
    }
  }

  @Test("Concurrent loads add each stored hub once")
  func concurrentLoadsAddEachHubOnce() throws {
    let dir = FileManager.default.temporaryDirectory
      .appendingPathComponent("rrc-load-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: dir) }
    let writer = RRCManager(identity: Identity(), storagePath: dir)
    for i in 0..<20 { _ = writer.addHub(hash: Data(repeating: UInt8(i), count: 16)) }

    for _ in 0..<50 {
      let manager = RRCManager(identity: Identity(), storagePath: dir)
      DispatchQueue.concurrentPerform(iterations: 8) { _ in manager.load() }
      #expect(manager.hubs.count == 20)
    }
  }
}
