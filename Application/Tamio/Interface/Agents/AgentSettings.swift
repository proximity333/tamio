//
//  AgentSettings.swift
//  Tamio (macOS)
//
//  Pure AppKit Settings › MCP sections: Server, Setup, and Activity.
//

import AppKit
import Combine
import TamioDesign
import TamioModule

@MainActor
enum AgentSettingsBuilder {
    static func makeServerSection() -> NSView {
        AgentServerSectionView()
    }

    static func makeSetupSection() -> NSView {
        AgentSetupSectionView()
    }

    static func makeActivitySection() -> NSView {
        AgentActivitySectionView()
    }
}

@MainActor
private final class AgentServerSectionView: RXFlippedView {
    private let stack = NSStackView()
    private var cancellable: AnyCancellable?

    override init(frame: NSRect) {
        super.init(frame: frame)
        stack.orientation = .vertical
        stack.alignment = .width
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        stack.rxPinEdges(to: self)

        cancellable = AgentBridge.shared.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.rebuild() }
        rebuild()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError()
    }

    private func rebuild() {
        for sub in stack.arrangedSubviews {
            stack.removeArrangedSubview(sub); sub.removeFromSuperview()
        }
        let bridge = AgentBridge.shared

        let sw = NSSwitch()
        sw.controlSize = .small
        sw.state = bridge.isEnabled ? .on : .off
        let box = AgentSwitchBox { bridge.isEnabled = $0 }
        sw.target = box
        sw.action = #selector(AgentSwitchBox.changed(_:))
        objc_setAssociatedObject(sw, &AgentSwitchBox.key, box, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        let dot = RXStatusDotView(bridge.isRunning ? .success : .off, size: .small)
        let stLabel = NSTextField.rxLabel(bridge.isRunning ? String(localized: "Running") : String(localized: "Off"), font: .rxBody, color: .rxInkSecondary)
        let stRow = NSStackView(views: [dot, stLabel])
        stRow.orientation = .horizontal
        stRow.alignment = .centerY
        stRow.spacing = 6

        var rows: [NSView] = [
            RXFormRowView(
                title: String(localized: "MCP server"),
                description: String(localized: "Agents (Claude Code, Codex, any MCP client) can list your servers and their live status, and, when you approve, run commands and manage servers, keys, snippets and port forwards. They never get passwords or private keys."),
                control: sw
            ),
            RXFormRowView(title: String(localized: "Status"), control: stRow),
            RXFormRowView(
                title: String(localized: "Approvals"),
                description: String(localized: "Every command and change asks you first. “Allow for 1 Hour” lets that agent go on without asking until then; “Always Allow” lets it work on its own, while you are away, until you revoke it here."),
                control: NSView()
            ),
        ]

        for client in bridge.alwaysAllowed {
            let revoke = RXButton(title: String(localized: "Revoke"), kind: .bordered, size: .small) {
                bridge.revokeAlways(client)
            }
            rows.append(RXFormRowView(
                title: client,
                description: String(localized: "Always allowed: runs commands and makes changes without asking."),
                control: revoke
            ))
        }

        for (i, r) in rows.enumerated() {
            stack.addArrangedSubview(r)
            if i < rows.count - 1 {
                stack.addArrangedSubview(RXHairlineView())
            }
        }
    }
}

@MainActor
private final class AgentSetupSectionView: RXFlippedView {
    private let skillDescLabel: NSTextField

    override init(frame: NSRect) {
        skillDescLabel = NSTextField.rxLabel(
            String(localized: "Teaches an agent the rules: read a server's activity first, run through Tamio, report what it does by other means."),
            font: .rxHelp,
            color: .rxInkSecondary,
            wraps: true
        )
        super.init(frame: frame)
        let bridge = AgentBridge.shared

        let copySkill = RXButton(title: String(localized: "Copy Command"), kind: .bordered) {
            Dialogs.sendPasteboard(str: bridge.skillInstallCommand)
        }
        copySkill.toolTip = bridge.skillInstallCommand

        let installSkill = RXButton(title: String(localized: "Install Skill"), kind: .primary) { [weak self] in
            let msg = bridge.installSkill().map { String(localized: "Not installed: \($0)") }
                ?? String(localized: "Installed in ~/.claude/skills/tamio.")
            self?.skillDescLabel.stringValue = msg
        }
        let skillButtons = NSStackView(views: [copySkill, installSkill])
        skillButtons.orientation = .horizontal
        skillButtons.spacing = RX.Space.s2

        let skillRow = RXFormRowView(
            title: String(localized: "Tamio skill"),
            description: skillDescLabel.stringValue,
            control: skillButtons
        )

        let rows: [NSView] = [
            makeCopyRow(String(localized: "Claude Code"), description: String(localized: "Run once in Terminal."), text: bridge.claudeCommand),
            makeCopyRow("Codex", description: String(localized: "Add to ~/.codex/config.toml."), text: bridge.codexConfig),
            skillRow,
            makeCopyRow(String(localized: "Prompt"), description: String(localized: "Paste into any agent: where Tamio's MCP server and skill are, and how to use them."), text: bridge.agentPrompt),
        ]

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .width
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        for (i, r) in rows.enumerated() {
            stack.addArrangedSubview(r)
            if i < rows.count - 1 {
                stack.addArrangedSubview(RXHairlineView())
            }
        }
        addSubview(stack)
        stack.rxPinEdges(to: self)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError()
    }

    private func makeCopyRow(_ title: String, description: String, text: String) -> NSView {
        let codeBox = NSView()
        codeBox.wantsLayer = true
        codeBox.layer?.cornerRadius = 8
        codeBox.layer?.backgroundColor = NSColor.rxSurfaceSunken.cgColor

        let code = NSTextField.rxLabel(text, font: .rxCode, color: .rxInk, wraps: true)
        code.isSelectable = true
        code.translatesAutoresizingMaskIntoConstraints = false
        codeBox.addSubview(code)
        code.rxPinEdges(to: codeBox, insets: NSEdgeInsets(top: RX.Space.s2, left: RX.Space.s2, bottom: RX.Space.s2, right: RX.Space.s2))
        codeBox.widthAnchor.constraint(lessThanOrEqualToConstant: 360).isActive = true

        let copyBtn = RXButton(title: String(localized: "Copy"), kind: .bordered, size: .small) {
            Dialogs.sendPasteboard(str: text)
        }
        let col = NSStackView(views: [codeBox, copyBtn])
        col.orientation = .vertical
        col.alignment = .trailing
        col.spacing = RX.Space.s2
        return RXFormRowView(title: title, description: description, alignTop: true, control: col)
    }
}

// MARK: - Activity

/// One activity entry: the summary and metadata always, with long commands
/// and task steps collapsed until clicked. Whole or not at all: a short
/// detail shows whole; a longer one, or a task's steps, shows behind a click.
@MainActor
final class AgentActivityRowView: RXFlippedView {
    private let contentStack = NSStackView()
    private let summaryLabel = NSTextField.rxLabel("", font: .rxBodyStrong, color: .rxInk, wraps: true)
    private let timeLabel = NSTextField.rxLabel("", font: .rxHelp, color: .rxInkSecondary)
    private let metaLabel = NSTextField.rxLabel("", font: .rxHelp, color: .rxInkSecondary, wraps: true)
    private let detailLabel = NSTextField.rxLabel("", font: .rxCode, color: .rxInk, wraps: true)
    private let toggleWrap = NSView()
    private let toggleButton = NSButton()
    private let expandedStack = NSStackView()
    private let hairline = RXHairlineView()

    private var entry: AgentActivity?
    private(set) var entryID: UUID?
    private var revision: Date = .distantPast
    private var showsHosts = false
    private var expanded = false
    var onToggleExpand: ((UUID) -> Void)?

    override init(frame: NSRect) {
        super.init(frame: frame)

        contentStack.orientation = .vertical
        contentStack.alignment = .leading
        contentStack.spacing = 3
        contentStack.detachesHiddenViews = true
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        summaryLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        metaLabel.translatesAutoresizingMaskIntoConstraints = false
        detailLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.setContentHuggingPriority(.required, for: .horizontal)
        timeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let spacer = NSView()
        spacer.translatesAutoresizingMaskIntoConstraints = false
        spacer.setContentHuggingPriority(.init(1), for: .horizontal)
        let top = NSStackView(views: [summaryLabel, spacer, timeLabel])
        top.orientation = .horizontal
        top.alignment = .centerY
        top.spacing = RX.Space.s2
        top.translatesAutoresizingMaskIntoConstraints = false

        detailLabel.isSelectable = true
        detailLabel.isHidden = true

        expandedStack.orientation = .vertical
        expandedStack.alignment = .leading
        expandedStack.spacing = 4
        expandedStack.detachesHiddenViews = true
        expandedStack.isHidden = true
        expandedStack.translatesAutoresizingMaskIntoConstraints = false

        toggleButton.isBordered = false
        toggleButton.setButtonType(.momentaryPushIn)
        toggleButton.imagePosition = .imageLeading
        toggleButton.imageHugsTitle = true
        toggleButton.focusRingType = .none
        toggleButton.target = self
        toggleButton.action = #selector(togglePressed)
        toggleButton.translatesAutoresizingMaskIntoConstraints = false
        toggleWrap.translatesAutoresizingMaskIntoConstraints = false
        toggleWrap.addSubview(toggleButton)
        NSLayoutConstraint.activate([
            toggleButton.leadingAnchor.constraint(equalTo: toggleWrap.leadingAnchor),
            toggleButton.topAnchor.constraint(equalTo: toggleWrap.topAnchor),
            toggleButton.bottomAnchor.constraint(equalTo: toggleWrap.bottomAnchor),
            toggleButton.trailingAnchor.constraint(lessThanOrEqualTo: toggleWrap.trailingAnchor),
        ])
        toggleWrap.isHidden = true

        for view in [top, metaLabel, detailLabel, toggleWrap, expandedStack] as [NSView] {
            contentStack.addArrangedSubview(view)
            view.widthAnchor.constraint(equalTo: contentStack.widthAnchor).isActive = true
        }

        addSubview(contentStack)
        addSubview(hairline)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: RX.Space.s2),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: hairline.topAnchor, constant: -RX.Space.s2),
            hairline.leadingAnchor.constraint(equalTo: leadingAnchor),
            hairline.trailingAnchor.constraint(equalTo: trailingAnchor),
            hairline.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError()
    }

    func configure(entry: AgentActivity, showsHosts: Bool, expanded: Bool) {
        if entryID == entry.id, revision == entry.lastChange, self.showsHosts == showsHosts, self.expanded == expanded {
            return
        }
        self.entry = entry
        entryID = entry.id
        revision = entry.lastChange
        self.showsHosts = showsHosts
        self.expanded = expanded

        summaryLabel.stringValue = entry.summary
        timeLabel.stringValue = RXFormat.relative(entry.date)
        let metaParts: [String?] = [
            entry.client,
            entry.device,
            showsHosts ? entry.hostNames.joined(separator: ", ") : nil,
            entry.outcome,
        ]
        metaLabel.stringValue = metaParts.compactMap(\.self).filter { !$0.isEmpty }.joined(separator: " · ")
        metaLabel.textColor = entry.outcome.hasPrefix("declined") ? .rxWarning : .rxInkSecondary
        updateContent()
    }

    func setExpanded(_ expanded: Bool) {
        guard self.expanded != expanded else { return }
        self.expanded = expanded
        updateContent()
    }

    @objc private func togglePressed() {
        guard let entryID else { return }
        onToggleExpand?(entryID)
    }

    private func appendExpanded(_ view: NSView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        expandedStack.addArrangedSubview(view)
        view.widthAnchor.constraint(equalTo: expandedStack.widthAnchor).isActive = true
    }

    private func updateContent() {
        guard let entry else { return }
        let steps = entry.steps ?? []
        let hasSteps = steps.count > 1
        let lines = entry.detail.split(separator: "\n").count
        let showDetail = !entry.detail.isEmpty && !(expanded && hasSteps) && (expanded || lines <= 3)
        detailLabel.isHidden = !showDetail
        detailLabel.stringValue = showDetail ? entry.detail : ""

        let hasResults = !entry.results.isEmpty
        let canExpand = hasSteps || lines > 3 || hasResults
        toggleWrap.isHidden = !canExpand
        if canExpand {
            let title = if expanded {
                String(localized: "Hide")
            } else if hasSteps {
                String(localized: "Show \(steps.count) steps")
            } else if lines > 3 {
                String(localized: "Show \(lines) lines")
            } else {
                String(localized: "Show output")
            }
            let attributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.rxHelp,
                .foregroundColor: NSColor.rxAccent,
            ]
            toggleButton.attributedTitle = NSAttributedString(string: title, attributes: attributes)
            toggleButton.image = RXIcon.nsImage(expanded ? "chevron.up" : "chevron.right", pointSize: 10, weight: .semibold)
            toggleButton.contentTintColor = .rxAccent
        }

        for sub in expandedStack.arrangedSubviews {
            expandedStack.removeArrangedSubview(sub)
            sub.removeFromSuperview()
        }
        guard expanded else {
            expandedStack.isHidden = true
            return
        }
        if hasSteps {
            for (index, step) in steps.enumerated() {
                let failed = step.outcome.hasPrefix("declined") || step.results.contains { $0.exitCode != 0 }
                let header = NSTextField.rxLabel(
                    "\(index + 1). " + step.summary + " · " + step.outcome,
                    font: .rxHelp,
                    color: failed ? .rxWarning : .rxInkSecondary,
                    wraps: true
                )
                appendExpanded(header)
                let line = NSTextField.rxLabel(
                    AgentActivity.line(step),
                    font: .monospacedSystemFont(ofSize: 11, weight: .regular),
                    color: .rxInk,
                    wraps: true
                )
                line.isSelectable = true
                appendExpanded(line)
            }
        } else if hasResults {
            for result in entry.results {
                let host = result.host.isEmpty ? "?" : result.host
                let code = result.exitCode.map { String(localized: "exit \($0)") } ?? String(localized: "no exit code")
                let header = NSTextField.rxLabel(
                    host + " · " + code,
                    font: .rxHelp,
                    color: result.exitCode == 0 ? .rxInkSecondary : .rxDanger,
                    wraps: true
                )
                appendExpanded(header)
                if !result.tail.isEmpty {
                    let tail = result.tail.split(separator: "\n").suffix(6).joined(separator: "\n")
                    if !tail.isEmpty {
                        let tailLabel = NSTextField.rxLabel(
                            tail,
                            font: .monospacedSystemFont(ofSize: 11, weight: .regular),
                            color: .rxInkSecondary,
                            wraps: true
                        )
                        tailLabel.isSelectable = true
                        appendExpanded(tailLabel)
                    }
                }
            }
        }
        expandedStack.isHidden = expandedStack.arrangedSubviews.isEmpty
    }
}

@MainActor
private final class AgentActivitySectionView: RXFlippedView {
    private struct ServerOption: Equatable {
        let id: String
        let name: String
    }

    private let rootStack = NSStackView()
    private let serverPopUp: NSPopUpButton
    private let filterRow: RXFormRowView
    private let filterDivider = RXHairlineView()
    private let entriesStack = NSStackView()
    private let emptyRow: RXFormRowView
    private let footerWrap = NSView()
    private let log = AgentServer.shared.log

    private var selectedServer: String?
    private var cancellable: AnyCancellable?
    private var refreshScheduled = false
    private var serverOptions: [ServerOption] = []
    private var rowViews: [UUID: AgentActivityRowView] = [:]
    private var rowWidthConstraints: [UUID: NSLayoutConstraint] = [:]
    private var displayedIDs: [UUID] = []
    private var expandedIDs: Set<UUID> = []

    override init(frame: NSRect) {
        let popup = NSPopUpButton()
        serverPopUp = popup
        filterRow = RXFormRowView(
            title: String(localized: "Server"),
            description: String(localized: "Show what agents did on one server, or on all of them."),
            control: popup
        )
        emptyRow = RXFormRowView(
            title: String(localized: "No activity yet"),
            description: String(localized: "What agents run and change, and what they report, shows here and on each server."),
            control: NSView()
        )
        super.init(frame: frame)

        rootStack.orientation = .vertical
        rootStack.alignment = .width
        rootStack.spacing = 0
        rootStack.detachesHiddenViews = true
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rootStack)
        rootStack.rxPinEdges(to: self)

        entriesStack.orientation = .vertical
        entriesStack.alignment = .width
        entriesStack.spacing = 0
        entriesStack.translatesAutoresizingMaskIntoConstraints = false

        let box = AgentPopUpBox { [weak self] val in
            guard let self else { return }
            let next = val.isEmpty ? nil : val
            guard next != selectedServer else { return }
            selectedServer = next
            refresh()
        }
        serverPopUp.target = box
        serverPopUp.action = #selector(AgentPopUpBox.changed(_:))
        objc_setAssociatedObject(serverPopUp, &AgentPopUpBox.key, box, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        let clearBtn = RXButton(title: String(localized: "Clear Activity…"), kind: .bordered, size: .small) { [weak self] in
            Dialogs.requiresConfirmation(
                message: String(localized: "Clear all agent activity?"),
                informative: String(localized: "It is cleared on this Mac only; with iCloud sync, other Macs keep theirs."),
                confirmTitle: String(localized: "Clear"),
                destructive: true
            ) { confirmed in
                if confirmed {
                    self?.log.clear()
                }
            }
        }
        let footer = NSStackView(views: [NSView(), clearBtn])
        footer.orientation = .horizontal
        footer.translatesAutoresizingMaskIntoConstraints = false
        footerWrap.addSubview(footer)
        footer.rxPinEdges(to: footerWrap, insets: NSEdgeInsets(top: RX.Space.s2, left: 0, bottom: RX.Space.s2, right: 0))

        rootStack.addArrangedSubview(filterRow)
        rootStack.addArrangedSubview(filterDivider)
        rootStack.addArrangedSubview(entriesStack)
        rootStack.addArrangedSubview(emptyRow)
        rootStack.addArrangedSubview(footerWrap)
        entriesStack.widthAnchor.constraint(equalTo: rootStack.widthAnchor).isActive = true
        filterRow.isHidden = true
        filterDivider.isHidden = true
        entriesStack.isHidden = true
        emptyRow.isHidden = true
        footerWrap.isHidden = true

        cancellable = log.objectWillChange.sink { [weak self] _ in
            self?.scheduleRefresh()
        }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            scheduleRefresh()
        }
    }

    private func scheduleRefresh() {
        guard window != nil, !refreshScheduled else { return }
        refreshScheduled = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            refreshScheduled = false
            guard window != nil else { return }
            refresh()
        }
    }

    private func refresh() {
        let entries = log.entries
        guard !entries.isEmpty else {
            selectedServer = nil
            updateServerPopup([])
            clearRows()
            filterRow.isHidden = true
            filterDivider.isHidden = true
            entriesStack.isHidden = true
            footerWrap.isHidden = true
            showEmpty(
                title: String(localized: "No activity yet"),
                description: String(localized: "What agents run and change, and what they report, shows here and on each server.")
            )
            return
        }

        var names: [String: String] = [:]
        for entry in entries {
            for (id, name) in zip(entry.hosts, entry.hostNames) {
                names[id] = name
            }
        }
        for machine in TamioStore.shared.machineGroup.machines where names[machine.id.uuidString] != nil {
            names[machine.id.uuidString] = machine.name
        }
        let options = names.map { ServerOption(id: $0.key, name: $0.value) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        if let selectedServer, !options.contains(where: { $0.id == selectedServer }) {
            self.selectedServer = nil
        }
        updateServerPopup(options)

        filterRow.isHidden = false
        filterDivider.isHidden = false
        footerWrap.isHidden = false
        let matching = selectedServer.map { id in entries.filter { $0.hosts.contains(id) } } ?? entries
        if matching.isEmpty {
            clearRows()
            entriesStack.isHidden = true
            showEmpty(
                title: String(localized: "No activity on this server"),
                description: String(localized: "Agents have not run or changed anything here yet.")
            )
            return
        }
        emptyRow.isHidden = true
        entriesStack.isHidden = false
        syncRows(Array(matching.suffix(50).reversed()))
    }

    private func showEmpty(title: String, description: String) {
        emptyRow.titleLabel.stringValue = title
        emptyRow.descriptionLabel?.stringValue = description
        emptyRow.invalidateIntrinsicContentSize()
        emptyRow.needsLayout = true
        emptyRow.isHidden = false
    }

    private func updateServerPopup(_ options: [ServerOption]) {
        guard options != serverOptions else { return }
        serverOptions = options
        serverPopUp.removeAllItems()
        serverPopUp.addItem(withTitle: String(localized: "All Servers"))
        serverPopUp.lastItem?.representedObject = ""
        for option in options {
            serverPopUp.addItem(withTitle: option.name)
            serverPopUp.lastItem?.representedObject = option.id
        }
        if let selectedServer, let index = options.firstIndex(where: { $0.id == selectedServer }) {
            serverPopUp.selectItem(at: index + 1)
        } else {
            serverPopUp.selectItem(at: 0)
        }
    }

    private func constrainRow(_ row: AgentActivityRowView, id: UUID) {
        guard rowWidthConstraints[id] == nil else { return }
        row.translatesAutoresizingMaskIntoConstraints = false
        let constraint = row.widthAnchor.constraint(equalTo: entriesStack.widthAnchor)
        constraint.isActive = true
        rowWidthConstraints[id] = constraint
    }

    private func releaseRowConstraint(_ id: UUID) {
        rowWidthConstraints.removeValue(forKey: id)?.isActive = false
    }

    private func clearRows() {
        for constraint in rowWidthConstraints.values {
            constraint.isActive = false
        }
        rowWidthConstraints.removeAll()
        for sub in entriesStack.arrangedSubviews {
            entriesStack.removeArrangedSubview(sub)
            sub.removeFromSuperview()
        }
        rowViews.removeAll()
        displayedIDs.removeAll()
        expandedIDs.removeAll()
    }

    private func syncRows(_ shown: [AgentActivity]) {
        let newIDs = shown.map(\.id)
        let shownIDs = Set(newIDs)
        expandedIDs.formIntersection(shownIDs)
        let showsHosts = selectedServer == nil

        let removedIDs = rowViews.keys.filter { !shownIDs.contains($0) }
        for id in removedIDs {
            releaseRowConstraint(id)
            guard let row = rowViews.removeValue(forKey: id) else { continue }
            entriesStack.removeArrangedSubview(row)
            row.removeFromSuperview()
        }

        for entry in shown {
            let row: AgentActivityRowView
            if let existing = rowViews[entry.id] {
                row = existing
            } else {
                row = AgentActivityRowView()
                row.onToggleExpand = { [weak self] id in self?.toggleExpanded(id) }
                rowViews[entry.id] = row
            }
            row.configure(entry: entry, showsHosts: showsHosts, expanded: expandedIDs.contains(entry.id))
        }

        guard newIDs != displayedIDs else { return }
        let oldIDs = displayedIDs
        let oldSet = Set(oldIDs)
        var frontCount = 0
        while frontCount < newIDs.count, !oldSet.contains(newIDs[frontCount]) {
            frontCount += 1
        }
        let rest = Array(newIDs[frontCount...])
        let arrangedIDs = entriesStack.arrangedSubviews.compactMap { ($0 as? AgentActivityRowView)?.entryID }
        let prependedOnly = frontCount > 0
            && rest == Array(oldIDs.prefix(rest.count))
            && arrangedIDs == rest

        if prependedOnly {
            for (index, id) in newIDs[..<frontCount].enumerated() {
                guard let row = rowViews[id] else { continue }
                entriesStack.insertArrangedSubview(row, at: index)
                constrainRow(row, id: id)
            }
        } else {
            for constraint in rowWidthConstraints.values {
                constraint.isActive = false
            }
            rowWidthConstraints.removeAll()
            for sub in entriesStack.arrangedSubviews {
                entriesStack.removeArrangedSubview(sub)
                sub.removeFromSuperview()
            }
            for id in newIDs {
                if let row = rowViews[id] {
                    entriesStack.addArrangedSubview(row)
                    constrainRow(row, id: id)
                }
            }
        }
        displayedIDs = newIDs
    }

    private func toggleExpanded(_ id: UUID) {
        guard let row = rowViews[id] else { return }
        if expandedIDs.contains(id) {
            expandedIDs.remove(id)
            row.setExpanded(false)
        } else {
            expandedIDs.insert(id)
            row.setExpanded(true)
        }
    }
}

private final class AgentSwitchBox: NSObject {
    nonisolated(unsafe) static var key: UInt8 = 0
    private let handler: (Bool) -> Void
    init(_ handler: @escaping (Bool) -> Void) {
        self.handler = handler
    }

    @objc func changed(_ sender: NSSwitch) {
        handler(sender.state == .on)
    }
}

private final class AgentPopUpBox: NSObject {
    nonisolated(unsafe) static var key: UInt8 = 0
    private let handler: (String) -> Void
    init(_ handler: @escaping (String) -> Void) {
        self.handler = handler
    }

    @objc func changed(_ sender: NSPopUpButton) {
        handler((sender.selectedItem?.representedObject as? String) ?? "")
    }
}
