//
//  AppRouter.swift
//  Tamio (macOS)
//
//  The main window's navigation state and the actions that open sessions.
//

import Combine
import Foundation
import MachineStatusView
import TamioModule
import TamioTerminal

enum Route: Hashable {
    case home
    case assistant
    case servers
    case identities
    case snippets
    case portForward
    case settings
    case terminal(UUID)
    case monitor(UUID)
    case transfer(UUID)
}

/// The router and everything it publishes are main-thread state, like the
/// interface it drives.
@MainActor
final class AppRouter: ObservableObject {
    static let shared = AppRouter()

    @Published var route: Route = .home {
        didSet {
            if !route.isSession {
                lastPlace = route
            } else if let owner = owner(of: route) {
                lastRoute[owner] = route
                if case let .terminal(id) = route {
                    lastTerminal[owner] = id
                }
            }
        }
    }

    /// The page each server (or Quick Connect terminal) showed last, so its
    /// sidebar row returns to the same tool.
    private var lastRoute: [SessionOwner: Route] = [:]
    /// The terminal each server showed last, for the switcher's Terminal.
    private var lastTerminal: [SessionOwner: UUID] = [:]

    /// The server's terminal used last, else its first.
    func preferredTerminal(of owner: SessionOwner) -> TerminalManager.Context? {
        let open = terminals(of: owner)
        return open.first { $0.id == lastTerminal[owner] } ?? open.first
    }

    /// The last page that is not a session; closing a session returns here.
    private(set) var lastPlace: Route = .home
    /// The sidebar is shown. Changed through `toggleSidebar()`, which moves
    /// the content over it.
    @Published private(set) var sidebarOpen = true

    /// Shows or hides the sidebar: the content's leading edge slides across
    /// to fill the window, or back to show the sidebar where it stands.
    func toggleSidebar() {
        SidebarSlide.shared.begin()
        sidebarOpen.toggle()
    }

    /// The server editor panel at the trailing edge of the window: a new
    /// server, or one being edited. Nil when the panel is closed.
    @Published var serverEditor: ServerEditorTarget?
    /// Opens the panel for a new server from anywhere (menu, Home, Servers).
    var presentNewServer: Bool {
        get { serverEditor == .new }
        set { serverEditor = newValue ? .new : nil }
    }

    /// Settings category to show when Settings opens.
    /// Settings follows this itself, so a change of category does not go
    /// through every view that watches the router.
    let settingsNavigation = ConfigNavigation(SettingsCategory.general)
    var settingsSelection: String {
        get { settingsNavigation.selection }
        set { settingsNavigation.go(newValue) }
    }

    private var cancellables = Set<AnyCancellable>()
    /// Every open page, each server's pages together, in the order the
    /// sidebar lists them. A close reads it to see where the page in view
    /// sat, so the page after it can take its place.
    private var knownSessionOrder: [Route] = []

    private init() {
        // Whatever closes a session — ⌘W, the sidebar's menu, or the session
        // ending by itself — the page after it takes its place.
        observeSessions(TerminalManager.shared.$sessionContexts) { sessions in
            sessions.map(Self.page)
                + FileTransferManager.shared.transfers.map { (.transfer($0.id), .server($0.machine.id)) }
                + MonitorCenter.shared.sessions.map { (.monitor($0.id), .server($0.machine.id)) }
        }
        observeSessions(MonitorCenter.shared.$sessions) { sessions in
            TerminalManager.shared.sessionContexts.map(Self.page)
                + FileTransferManager.shared.transfers.map { (.transfer($0.id), .server($0.machine.id)) }
                + sessions.map { (.monitor($0.id), .server($0.machine.id)) }
        }
        observeSessions(FileTransferManager.shared.$transfers) { transfers in
            TerminalManager.shared.sessionContexts.map(Self.page)
                + transfers.map { (.transfer($0.id), .server($0.machine.id)) }
                + MonitorCenter.shared.sessions.map { (.monitor($0.id), .server($0.machine.id)) }
        }
        knownSessionOrder = orderedSessionRoutes()
    }

    /// A terminal's page and who it belongs to: its server, or the command
    /// itself for a Quick Connect (or local) session.
    private static func page(_ context: TerminalManager.Context) -> (Route, SessionOwner) {
        (.terminal(context.id), context.remoteType == .machine ? .server(context.machine.id) : .command(context.id))
    }

    private func observeSessions<Element: Identifiable>(
        _ publisher: Published<[Element]>.Publisher,
        _ pages: @escaping ([Element]) -> [(Route, SessionOwner)]
    ) where Element.ID == UUID {
        publisher
            .sink { [weak self] elements in
                self?.sessionListChanged(to: pages(elements))
            }
            .store(in: &cancellables)
    }

    /// The open pages in the order the sidebar shows them: each server's
    /// terminals, files and monitor together, the servers in the order their
    /// first page opened.
    private func orderedSessionRoutes() -> [Route] {
        openOwners.flatMap { routes(of: $0) }
    }

    /// The same order, built from a list that may be newer than the managers:
    /// their published value arrives before the property itself changes.
    private static func groupedSessionRoutes(_ pages: [(Route, SessionOwner)]) -> [Route] {
        var seen = Set<SessionOwner>()
        var owners: [SessionOwner] = []
        for page in pages where seen.insert(page.1).inserted {
            owners.append(page.1)
        }
        return owners.flatMap { owner in pages.filter { $0.1 == owner }.map(\.0) }
    }

    /// When the page in view leaves the open pages, the one after it takes
    /// its place — else the one before it, else the last place.
    private func sessionListChanged(to pages: [(Route, SessionOwner)]) {
        let newOrder = Self.groupedSessionRoutes(pages)
        let oldOrder = knownSessionOrder
        let closed = oldOrder.contains(route) && !newOrder.contains(route)
        var neighbour: Route?
        if closed, let index = oldOrder.firstIndex(of: route) {
            let remaining = oldOrder.filter { newOrder.contains($0) }
            let after = oldOrder[(index + 1)...].first { remaining.contains($0) }
            let before = oldOrder[..<index].last { remaining.contains($0) }
            neighbour = after ?? before
        }
        knownSessionOrder = newOrder
        if closed {
            route = neighbour ?? lastPlace
        }
    }

    private var opensAutomatically: Bool {
        TamioStore.shared.openInterfaceAutomatically
    }

    // MARK: - Session actions

    /// A terminal on the server; `force` opens another without asking when
    /// one is open (Duplicate Terminal).
    func openTerminal(machine: RDMachine.ID, force: Bool = false) {
        let machineObject = TamioStore.shared.machineGroup[machine]
        guard machineObject.isNotPlaceholder() else {
            Dialogs.presentError(with: String(localized: "This server's details could not be read."))
            return
        }
        TerminalManager.shared.createSession(withMachineObject: machineObject, force: force) { [weak self] context in
            guard let self, force || opensAutomatically else { return }
            route = .terminal(context.id)
        }
    }

    /// A new terminal on the server that runs `initialCommand` once signed in.
    func openTerminal(machine: RDMachine.ID, initialCommand: String) {
        let manager = TerminalManager.shared
        let machineObject = TamioStore.shared.machineGroup[machine]
        guard machineObject.isNotPlaceholder() else { return }
        manager.createSession(withMachineObject: machineObject, force: true) { [weak self] context in
            context.initialCommand = initialCommand
            self?.route = .terminal(context.id)
        }
    }

    /// A terminal with a shell on this Mac, shown at once: the user asked for it.
    func openLocalTerminal() {
        let context = TerminalManager.shared.createLocalSession()
        route = .terminal(context.id)
    }

    func openTerminal(command: SSHCommandReader) {
        let context = TerminalManager.shared.createSession(withCommand: command)
        if opensAutomatically {
            route = .terminal(context.id)
        }
    }

    func openMonitor(machine: RDMachine.ID) {
        do {
            let session = try MonitorCenter.shared.begin(for: machine)
            route = .monitor(session.id)
        } catch {
            Dialogs.presentError(with: error.localizedDescription)
        }
    }

    func openFileTransfer(machine: RDMachine.ID) {
        let manager = FileTransferManager.shared
        if let existing = manager.transfers.first(where: { $0.machine.id == machine }) {
            route = .transfer(existing.id)
            return
        }
        manager.begin(for: machine)
        // Like Monitor, Files opens its page right away and connects in place.
        if let started = manager.transfers.last(where: { $0.machine.id == machine }) {
            route = .transfer(started.id)
        }
    }

    @MainActor
    func showInMenuBar(machine: RDMachine.ID) {
        MenubarTool.shared.createRuncat(for: machine)
    }

    /// Pick one or more servers, then open a terminal for each.
    @MainActor
    func openTerminals() {
        ServerPickerPanel.present(
            title: "Open Terminals",
            confirmTitle: "Open",
            allowsMany: true
        ) { machines in
            for machine in machines {
                TerminalManager.shared.createSession(withMachineID: machine) { _ in }
            }
            if let first = TerminalManager.shared.sessionContexts.last(where: { machines.contains($0.machine.id) }),
               self.opensAutomatically
            {
                self.route = .terminal(first.id)
            }
        }
    }

    // MARK: - Sessions by server

    /// Who a session page belongs to.
    func owner(of route: Route) -> SessionOwner? {
        switch route {
        case let .terminal(id):
            guard let context = TerminalManager.shared.sessionContexts.first(where: { $0.id == id }) else { return nil }
            return context.remoteType == .machine ? .server(context.machine.id) : .command(context.id)
        case let .transfer(id):
            return FileTransferManager.shared.transfers.first { $0.id == id }.map { .server($0.machine.id) }
        case let .monitor(id):
            return MonitorCenter.shared.session(withID: id).map { .server($0.machine.id) }
        default:
            return nil
        }
    }

    /// Every open session page, terminals first, then files and monitors.
    var sessionRoutes: [Route] {
        TerminalManager.shared.sessionContexts.map { .terminal($0.id) }
            + FileTransferManager.shared.transfers.map { .transfer($0.id) }
            + MonitorCenter.shared.sessions.map { .monitor($0.id) }
    }

    /// Servers and Quick Connect terminals with something open, in the order
    /// their first session opened.
    var openOwners: [SessionOwner] {
        var seen = Set<SessionOwner>()
        return sessionRoutes.compactMap(owner(of:)).filter { seen.insert($0).inserted }
    }

    /// The terminals of a server or Quick Connect command, in the order they opened.
    func terminals(of owner: SessionOwner) -> [TerminalManager.Context] {
        TerminalManager.shared.sessionContexts.filter { context in
            switch owner {
            case let .server(id): context.remoteType == .machine && context.machine.id == id
            case let .command(id): context.id == id
            }
        }
    }

    func routes(of owner: SessionOwner) -> [Route] {
        sessionRoutes.filter { self.owner(of: $0) == owner }
    }

    /// Shows a server's sessions: the tool it showed last, else the first open one.
    func show(_ owner: SessionOwner) {
        let open = routes(of: owner)
        if let last = lastRoute[owner], open.contains(last) {
            route = last
        } else if let first = open.first {
            route = first
        }
    }

    /// Whether ⌘W has a page to close now.
    var canCloseCurrentSession: Bool {
        guard let owner = owner(of: route) else { return false }
        return routes(of: owner).contains(route)
    }

    /// Closes the page the window shows now: ⌘W. Another open page takes its
    /// place — the one after it, else the one before it — and closing the
    /// only page leaves for the last place. Nothing to close on the other
    /// pages.
    @MainActor
    func closeCurrentSession() {
        let order = orderedSessionRoutes()
        guard let index = order.firstIndex(of: route) else { return }
        switch route {
        case let .terminal(id):
            if let context = TerminalManager.shared.sessionContexts.first(where: { $0.id == id }) {
                TerminalSessionActions.close(context, confirm: false)
            }
        case let .transfer(id):
            if let context = FileTransferManager.shared.transfers.first(where: { $0.id == id }) {
                FileTransferSessionActions.close(context)
            }
        case let .monitor(id):
            MonitorCenter.shared.end(id)
        default:
            return
        }
        // A pending confirmation keeps the page open, so there is nothing to
        // move to yet.
        let remaining = orderedSessionRoutes()
        guard !remaining.contains(order[index]) else { return }
        let before = order[..<index].last { remaining.contains($0) }
        let after = order[(index + 1)...].first { remaining.contains($0) }
        if let neighbour = after ?? before {
            route = neighbour
        }
    }

    /// Closes every session of a server or Quick Connect terminal.
    @MainActor
    func closeAll(_ owner: SessionOwner) {
        for route in routes(of: owner) {
            switch route {
            case let .terminal(id):
                if let context = TerminalManager.shared.sessionContexts.first(where: { $0.id == id }) {
                    TerminalManager.shared.closeSession(withContextID: context.id)
                }
            case let .transfer(id):
                FileTransferManager.shared.end(for: id)
            case let .monitor(id):
                MonitorCenter.shared.end(id)
            default:
                break
            }
        }
    }

    func openSettings(_ category: String = SettingsCategory.general) {
        settingsSelection = category
        route = .settings
    }
}

enum ServerEditorTarget: Hashable {
    case new
    case edit(RDMachine.ID)

    var machine: RDMachine.ID? {
        if case let .edit(id) = self {
            return id
        }
        return nil
    }
}

/// What owns a group of session pages: a saved server, or one Quick Connect
/// terminal (which has no saved server to group under).
enum SessionOwner: Hashable {
    case server(RDMachine.ID)
    case command(UUID)
}

extension Route {
    var isSession: Bool {
        switch self {
        case .terminal, .monitor, .transfer: true
        default: false
        }
    }
}

enum SettingsCategory {
    static let general = "general"
    static let about = "about"
}
