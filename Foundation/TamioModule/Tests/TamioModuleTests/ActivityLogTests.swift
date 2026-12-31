//
//  ActivityLogTests.swift
//  TamioModuleTests
//
//  Batched sync merges publish once, and pending writes reach the file on flush.
//

import Combine
@testable import TamioModule
import XCTest

@MainActor
final class ActivityLogTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func entry(_ command: String, at offset: TimeInterval) -> AgentActivity {
        AgentActivity(
            date: start.addingTimeInterval(offset), device: "Mac", client: "codex", tool: "run_command",
            hosts: ["web"], hostNames: ["web"], summary: "Run on 1 server", detail: command,
            outcome: "exit 0 on 1", results: []
        )
    }

    func testMergingABatchPublishesOnce() {
        let log = AgentActivityLog(file: nil)
        var notifications = 0
        let cancellable = log.$entries.dropFirst().sink { _ in notifications += 1 }
        log.merge((0 ..< 50).map { entry("command \($0)", at: TimeInterval($0)) })
        XCTAssertEqual(log.entries.count, 50)
        XCTAssertEqual(notifications, 1)
        withExtendedLifetime(cancellable) {}
    }

    func testMergingKeepsTheNewerCopyAndSortsOlderEntries() {
        let log = AgentActivityLog(file: nil)
        log.add(entry("newer", at: 10))
        var older = entry("first", at: 0)
        older.id = log.entries[0].id
        log.merge([older, entry("oldest", at: 5)])
        XCTAssertEqual(log.entries.map(\.detail), ["oldest", "newer"])
    }

    func testFlushWritesTheLatestEntries() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("agent-activity.json")
        let log = AgentActivityLog(file: file)
        log.add(entry("one", at: 0))
        log.add(entry("two", at: 1))
        log.flush()
        let data = try Data(contentsOf: file)
        let read = try JSONDecoder.activity.decode([AgentActivity].self, from: data)
        XCTAssertEqual(read.map(\.detail), ["one", "two"])
    }
}
