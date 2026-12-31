//
//  AgentActivity.swift
//  TamioModule
//
//  What agents did, server by server: every change and run through the MCP
//  server, and what agents report doing over their own SSH connections
//  (log_activity). Kept so the next agent, on this Mac or another, can read
//  what the last one did (get_activity). Entries sync with iCloud like the
//  servers they belong to; they never hold a secret.
//
//  An agent names the task a step serves ("Install nginx"), and every step
//  toward it goes in one entry: its apt update, its repository, its install.
//  The entry reads as what was done, with the steps under it.
//

import Foundation

public struct AgentActivity: Codable, Identifiable, Equatable, Sendable {
    public var id = UUID()
    public var date = Date()
    /// The Mac it happened on.
    public var device: String
    /// The MCP client ("claude-code", "codex"…).
    public var client: String
    /// The tool, or "report" for what an agent says it did itself.
    public var tool: String
    /// The servers it concerns, by id, and their names at the time.
    public var hosts: [String]
    public var hostNames: [String]
    /// One line: "Ran apt-get upgrade", "Added server prod-web-01".
    public var summary: String
    /// The command, what changed, or the agent's account.
    public var detail: String
    /// "ok", "declined", an error, or "exit 0 on 3, exit 1 on 1".
    public var outcome: String
    /// Per server, for runs: exit code and the output's last lines.
    public var results: [Result]
    /// The goal the steps served, when the agent named one; then `summary`
    /// is the task and `steps` hold what was done toward it.
    public var task: String?
    public var steps: [Step]?
    /// When the last step was added; a newer copy of the entry replaces an
    /// older one in sync.
    public var updated: Date?

    public struct Result: Codable, Equatable, Sendable {
        public var host: String
        public var exitCode: Int?
        public var tail: String
    }

    /// One action toward a task, as it would be an entry of its own.
    public struct Step: Codable, Equatable, Sendable {
        public var date: Date
        public var tool: String
        public var summary: String
        public var detail: String
        public var outcome: String
        public var results: [Result]
    }

    public var lastChange: Date {
        updated ?? date
    }

    /// The entry as a step of a task.
    var asStep: Step {
        Step(date: date, tool: tool, summary: summary, detail: detail, outcome: outcome, results: results)
    }

    /// One line per step: the command for a run, else what was done.
    public static func line(_ step: Step) -> String {
        step.tool.hasPrefix("run_") && !step.detail.isEmpty
            ? step.detail.split(separator: "\n").map { "$ " + $0 }.joined(separator: "\n")
            : step.summary
    }
}

@MainActor
public final class AgentActivityLog: ObservableObject {
    public static let limit = 5000

    @Published public private(set) var entries: [AgentActivity] = []

    /// Called with each new entry; iCloud sync sends it on.
    public var onRecord: ((AgentActivity) -> Void)?

    private let writer: ActivityFileWriter?

    public init(file: URL? = AgentActivityLog.defaultFile) {
        writer = file.map { ActivityFileWriter(file: $0) }
        if let file, let data = try? Data(contentsOf: file),
           let read = try? JSONDecoder.activity.decode([AgentActivity].self, from: data)
        {
            entries = read
        }
    }

    public static var defaultFile: URL? {
        guard let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        let folder = support.appendingPathComponent(Bundle.main.bundleIdentifier ?? "sb.moe.tamio", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("agent-activity.json")
    }

    public static var deviceName: String {
        #if DEBUG
            // Screenshots and tests name the Mac themselves.
            if let name = ProcessInfo.processInfo.environment["TAMIO_DEVICE_NAME"] {
                return name
            }
        #endif
        let name = ProcessInfo.processInfo.hostName
        return name.hasSuffix(".local") ? String(name.dropLast(6)) : name
    }

    /// A task's steps go in one entry while they keep coming: no more than
    /// this apart, from the same agent on the same Mac.
    public static let taskGap: TimeInterval = 3 * 3600
    public static let stepLimit = 100

    public func add(_ entry: AgentActivity, task: String? = nil) {
        let task = task?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !task.isEmpty else {
            insert(entry)
            onRecord?(entry)
            return
        }
        if let index = entries.lastIndex(where: {
            $0.task?.caseInsensitiveCompare(task) == .orderedSame && $0.client == entry.client
                && $0.device == entry.device && entry.date.timeIntervalSince($0.lastChange) < Self.taskGap
        }) {
            var grouped = entries[index]
            grouped.steps = Array(((grouped.steps ?? []) + [entry.asStep]).suffix(Self.stepLimit))
            Self.fill(&grouped, adding: entry)
            var updated = entries
            updated[index] = grouped
            entries = updated
            save()
            onRecord?(grouped)
            return
        }
        var grouped = entry
        grouped.task = task
        grouped.steps = [entry.asStep]
        grouped.hosts = []
        grouped.hostNames = []
        Self.fill(&grouped, adding: entry)
        insert(grouped)
        onRecord?(grouped)
    }

    /// The task's entry after a step: its servers, all its commands, and how
    /// the last step went.
    private static func fill(_ grouped: inout AgentActivity, adding step: AgentActivity) {
        for (id, name) in zip(step.hosts, step.hostNames) where !grouped.hosts.contains(id) {
            grouped.hosts.append(id)
            grouped.hostNames.append(name)
        }
        let steps = grouped.steps ?? []
        grouped.summary = grouped.task ?? step.summary
        grouped.detail = steps.map(AgentActivity.line).joined(separator: "\n")
        let count = steps.count
        grouped.outcome = count == 1 ? step.outcome : "\(count) steps · last: \(step.outcome)"
        grouped.results = step.results
        grouped.updated = step.date
    }

    /// An entry from another device, or a newer copy of one; not sent on
    /// again.
    public func merge(_ entry: AgentActivity) {
        merge([entry])
    }

    /// Merges a synced batch with a single publish and a single save: another
    /// device can bring dozens of entries at once.
    public func merge(_ incoming: [AgentActivity]) {
        guard !incoming.isEmpty else { return }
        var updated = entries
        var indexByID: [UUID: Int] = [:]
        indexByID.reserveCapacity(updated.count)
        for (index, entry) in updated.enumerated() {
            indexByID[entry.id] = index
        }
        var inserted = false
        var changed = false
        for entry in incoming {
            if let index = indexByID[entry.id] {
                guard entry.lastChange > updated[index].lastChange else { continue }
                updated[index] = entry
                changed = true
            } else {
                indexByID[entry.id] = updated.count
                updated.append(entry)
                inserted = true
                changed = true
            }
        }
        guard changed else { return }
        if inserted {
            updated.sort { $0.date < $1.date }
        }
        if updated.count > Self.limit {
            updated.removeFirst(updated.count - Self.limit)
        }
        entries = updated
        save()
    }

    private func insert(_ entry: AgentActivity) {
        var updated = entries
        if let last = updated.last, last.date <= entry.date {
            updated.append(entry)
        } else {
            let index = updated.firstIndex { $0.date > entry.date } ?? updated.count
            updated.insert(entry, at: index)
        }
        if updated.count > Self.limit {
            updated.removeFirst(updated.count - Self.limit)
        }
        entries = updated
        save()
    }

    public func entries(for machine: RDMachine.ID) -> [AgentActivity] {
        entries.filter { $0.hosts.contains(machine.uuidString) }
    }

    /// When this device's log was last cleared: sync brings back nothing
    /// from before then.
    public var clearedAt: Date? {
        UserDefaults.standard.object(forKey: Self.clearedKey) as? Date
    }

    private static let clearedKey = "sb.moe.tamio.agentActivity.clearedAt"

    public func clear() {
        entries = []
        UserDefaults.standard.set(Date(), forKey: Self.clearedKey)
        save()
    }

    /// Writes any pending changes now, for app termination.
    public func flush() {
        writer?.flush(entries)
    }

    private func save() {
        writer?.submit(entries)
    }
}

/// Encodes and writes the log off the main thread, coalescing writes while an
/// agent is busy so a large log never blocks the UI thread.
private final class ActivityFileWriter: @unchecked Sendable {
    private let file: URL
    private let queue = DispatchQueue(label: "sb.moe.tamio.agent-activity.writer", qos: .utility)
    private let lock = NSLock()
    private var pending: [AgentActivity]?
    private var scheduled = false
    private var writing = false

    /// Wait a moment before writing so a burst of steps becomes one save.
    private static let delay: TimeInterval = 0.5

    init(file: URL) {
        self.file = file
    }

    func submit(_ entries: [AgentActivity]) {
        lock.lock()
        pending = entries
        let shouldSchedule = !scheduled && !writing
        if shouldSchedule {
            scheduled = true
        }
        lock.unlock()
        if shouldSchedule {
            queue.asyncAfter(deadline: .now() + Self.delay) { [weak self] in
                self?.drain()
            }
        }
    }

    private func drain() {
        lock.lock()
        scheduled = false
        guard let snapshot = pending else {
            lock.unlock()
            return
        }
        pending = nil
        writing = true
        lock.unlock()

        let data = try? JSONEncoder.activity.encode(snapshot)
        if let data {
            try? data.write(to: file, options: .atomic)
        }

        lock.lock()
        writing = false
        let again = pending != nil
        if again {
            scheduled = true
        }
        lock.unlock()
        if again {
            queue.asyncAfter(deadline: .now() + Self.delay) { [weak self] in
                self?.drain()
            }
        }
    }

    /// Writes `entries` after any write already under way; used as the app quits.
    func flush(_ entries: [AgentActivity]) {
        lock.lock()
        pending = nil
        lock.unlock()
        queue.sync {
            guard let data = try? JSONEncoder.activity.encode(entries) else { return }
            try? data.write(to: file, options: .atomic)
        }
    }
}

extension JSONEncoder {
    static var activity: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

extension JSONDecoder {
    static var activity: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
