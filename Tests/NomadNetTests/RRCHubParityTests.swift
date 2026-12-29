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

/// Behaviors of `RRC.py` that `RRCHub` follows, checked through its packet handler.
@Suite("RRC hub parity")
struct RRCHubParityTests {

  private let peerA = Data(repeating: 0xA1, count: 16)
  private let peerB = Data(repeating: 0xB2, count: 16)

  private func packet(
    _ type: Int, room: String? = nil, body: CBOR.Value, src: Data? = nil, nick: String? = nil
  ) -> Data {
    var pairs: [(CBOR.Value, CBOR.Value)] = [
      (.uint(UInt64(RRC.Key.version)), .uint(UInt64(RRC.version))),
      (.uint(UInt64(RRC.Key.type)), .uint(UInt64(type))),
      (.uint(UInt64(RRC.Key.id)), .bytes(Data(repeating: 1, count: 8))),
      (.uint(UInt64(RRC.Key.ts)), .uint(0)),
      (.uint(UInt64(RRC.Key.src)), .bytes(src ?? peerA)),
      (.uint(UInt64(RRC.Key.body)), body),
    ]
    if let room { pairs.append((.uint(UInt64(RRC.Key.room)), .text(room))) }
    if let nick { pairs.append((.uint(UInt64(RRC.Key.nick)), .text(nick))) }
    return CBOR.encode(.map(pairs))
  }

  private func makeHub(rooms: [String] = []) -> (RRCManager, RRCHub) {
    let manager = RRCManager(identity: Identity())
    let hub = manager.addHub(hash: Data(repeating: 0xCD, count: 16))
    for room in rooms { hub.addRoom(room) }
    return (manager, hub)
  }

  @Test(
    "A join or part that names several members isn't announced as one member's",
    arguments: [RRC.MessageType.joined, RRC.MessageType.parted])
  func severalMembersAreNotAnnounced(type: Int) {
    let (manager, hub) = makeHub(rooms: ["lobby"])
    withExtendedLifetime(manager) {
      hub.onPacket(packet(type, room: "lobby", body: .array([.bytes(peerA), .bytes(peerB)])))
      #expect(hub.getMessages(room: "lobby").isEmpty)
      hub.onPacket(packet(type, room: "lobby", body: .array([.bytes(peerA)])))
      #expect(hub.getMessages(room: "lobby").count == 1)
    }
  }

  @Test("A nickname that contains a comma stays whole in a /who reply")
  func whoKeepsCommasInNicknames() throws {
    let full = String(repeating: "ab", count: 32)
    let reply = try #require(
      RRCHub.parseWhoNotice(
        "members in lobby: Smith, John (abcdef012345), \(full), bob, (001122334455), junk, \(full)")
    )
    #expect(reply.entries.map(\.nick) == ["Smith, John", nil, "bob,", nil])
    #expect(reply.entries.map(\.hex) == ["abcdef012345", full, "001122334455", full])
  }

  @Test("A long /who reply without a member parses in linear time")
  func whoWithoutMembersIsLinear() throws {
    let body = String(repeating: "x, ", count: 60_000)
    let start = ContinuousClock.now
    let reply = try #require(RRCHub.parseWhoNotice("members in lobby: " + body))
    #expect(reply.entries.isEmpty)
    #expect(ContinuousClock.now - start < .seconds(5))
  }

  @Test("A /list line without a topic drops the leading # and a carriage return")
  func listDropsTheHashSign() {
    let rooms = RRCHub.parseRoomListNotice(
      "Registered public rooms:\r\n  #Lobby\r\n  #dev - Talk\r")
    #expect(rooms == ["lobby": nil, "#dev": "Talk"])
  }

  @Test("A /list continuation line may end in a newline")
  func listFragmentWithNewline() {
    let (manager, hub) = makeHub()
    withExtendedLifetime(manager) {
      hub.onPacket(packet(RRC.MessageType.notice, body: .text("Registered public rooms:")))
      hub.onPacket(packet(RRC.MessageType.notice, body: .text("  lobby - General chat\n")))
      #expect(hub.availableRooms["lobby"] == .some("General chat"))
    }
  }

  @Test("An automatic /list or /who that can't be sent doesn't hide the next reply")
  func failedAutomaticCommandsLeaveNothingPending() throws {
    let (manager, hub) = makeHub()
    try withExtendedLifetime(manager) {
      hub.setAutoList(true)
      hub.setAutoWho(true)
      hub.sendHook = { _ in }
      try hub.joinRoom("lobby")
      hub.sendHook = nil
      hub.onPacket(packet(RRC.MessageType.welcome, body: .map([])))
      hub.onPacket(packet(RRC.MessageType.joined, room: "lobby", body: .array([])))
      #expect(hub.silentListPending == 0)
      #expect(hub.silentWhoRooms.isEmpty)
    }
  }

  @Test("A message without text still teaches the sender's nickname")
  func messageWithoutTextTeachesTheNickname() {
    let (manager, hub) = makeHub(rooms: ["lobby"])
    withExtendedLifetime(manager) {
      hub.onPacket(packet(RRC.MessageType.msg, room: " Lobby\n", body: .null, nick: "ann"))
      #expect(hub.displayNameFor(peerA) == "ann")
      #expect(hub.getMembers(room: "lobby") == [peerA])
      #expect(hub.getMessages(room: "lobby").isEmpty)
    }
  }

  @Test("An empty nickname is no nickname")
  func emptyNicknameIsNil() {
    let manager = RRCManager(identity: Identity(), nickname: "")
    let hub = manager.addHub(hash: Data(repeating: 0xCD, count: 16))
    withExtendedLifetime(manager) {
      #expect(hub.getEffectiveNick() == nil)
    }
  }

  @Test("An empty room name adds no room")
  func emptyRoomIsNotAdded() {
    let (manager, hub) = makeHub()
    withExtendedLifetime(manager) {
      hub.addRoom(" \n")
      #expect(hub.rooms.isEmpty)
    }
  }

  @Test("Clearing a room the hub doesn't know adds no message list")
  func clearingAnUnknownRoom() {
    let (manager, hub) = makeHub()
    withExtendedLifetime(manager) {
      hub.clearMessages("nowhere")
      #expect(hub.snapshotRoomsForSave().parted.isEmpty)
    }
  }

  @Test("A history record with missing fields loads with Python's defaults")
  func historyRecordDefaults() throws {
    let message = try #require(RRCHub.msgFromEntry(room: "lobby", entry: [:]))
    #expect(message.kind == "msg")
    #expect(message.text.isEmpty)
    #expect(message.ts == 0)
  }

  @Test("Of two announced resources of one size, the first announced is matched first")
  func resourcesOfOneSizeMatchInOrder() {
    for _ in 0..<20 {
      let (manager, hub) = makeHub(rooms: ["r0", "r1", "r2", "r3"])
      withExtendedLifetime(manager) {
        for index in 0..<4 {
          hub.onPacket(
            packet(
              RRC.MessageType.resourceEnvelope, room: " R\(index)\n",
              body: .map([
                (.uint(UInt64(RRC.ResField.id)), .bytes(Data([UInt8(index)]))),
                (.uint(UInt64(RRC.ResField.kind)), .text(RRC.ResKind.notice)),
                (.uint(UInt64(RRC.ResField.size)), .uint(5)),
              ])))
        }
        for index in 0..<4 {
          hub.resourceConcluded(payload: Data("text\(index)".utf8))
          #expect(hub.getMessages(room: "r\(index)").map(\.text) == ["text\(index)"])
        }
      }
    }
  }

  @Test("A slow network extends the wait for the hub's path and identity")
  func connectWaitFollowsTheMedium() {
    #expect(RRCHub.connectWait(mediumPathTimeout: 0) == 20)
    #expect(RRCHub.connectWait(mediumPathTimeout: 45) == 45)
  }
}
