//
//  SettingView.swift
//  TamioMobile
//
//  Pure UIKit Settings screen (General, Sync, Connection, Ghostty
//  Terminal configuration, About, Acknowledgements). The WebDAV sync
//  section is the SwiftUI form hosted in one cell.
//

import MachineStatusView
import SwiftUI
import TamioDesign
import TamioModule
import TamioTerminal
import UIKit

enum AppearancePreference: String, CaseIterable {
    case system
    case light
    case dark

    static let key = "sb.moe.tamio.appearance"

    var style: UIUserInterfaceStyle {
        switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }

    @MainActor
    func apply() {
        for scene in UIApplication.shared.connectedScenes {
            for window in (scene as? UIWindowScene)?.windows ?? [] {
                window.overrideUserInterfaceStyle = style
            }
        }
    }

    @MainActor
    static func applyStored() {
        let raw = UserDefaults.standard.string(forKey: key) ?? AppearancePreference.system.rawValue
        (AppearancePreference(rawValue: raw) ?? .system).apply()
    }
}

@MainActor
final class SettingsViewController: UITableViewController {
    private let intervals = [3, 5, 10, 15, 30, 60]

    init() {
        super.init(style: .insetGrouped)
        title = String(localized: "Settings")
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.backgroundColor = .rxWindow
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 52
    }

    override func numberOfSections(in _: UITableView) -> Int {
        6
    }

    override func tableView(_: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: 5 // General
        case 1: 1 // WebDAV Sync
        case 2: 4 // Connection & Monitor
        case 3: 1 // Terminal (Ghostty)
        case 4: 4 // About
        default: 3 // Acknowledgements
        }
    }

    override func tableView(_: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: String(localized: "General")
        case 1: String(localized: "Sync")
        case 2: String(localized: "Connection & Monitor")
        case 3: String(localized: "Terminal")
        case 4: String(localized: "About")
        default: String(localized: "Acknowledgements")
        }
    }

    override func tableView(_: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.backgroundColor = .rxSurface
        let store = TamioStore.shared

        switch (indexPath.section, indexPath.row) {
        // MARK: General

        case (0, 0):
            cell.selectionStyle = .none
            let current = UserDefaults.standard.string(forKey: AppearancePreference.key) ?? AppearancePreference.system.rawValue
            let seg = UISegmentedControl(items: [String(localized: "System"), String(localized: "Light"), String(localized: "Dark")])
            seg.selectedSegmentIndex = AppearancePreference.allCases.firstIndex(where: { $0.rawValue == current }) ?? 0
            seg.addAction(UIAction { [weak seg] _ in
                guard let seg else { return }
                let pref = AppearancePreference.allCases[seg.selectedSegmentIndex]
                UserDefaults.standard.set(pref.rawValue, forKey: AppearancePreference.key)
                pref.apply()
            }, for: .valueChanged)
            var cfg = cell.defaultContentConfiguration()
            cfg.text = String(localized: "Appearance")
            cell.contentConfiguration = cfg
            cell.accessoryView = seg

        case (0, 1):
            configureSwitch(cell, title: String(localized: "Show a session when it connects"), subtitle: String(localized: "Open the terminal as soon as it connects."), isOn: store.openInterfaceAutomatically) {
                store.openInterfaceAutomatically = $0
            }

        case (0, 2):
            configureSwitch(cell, title: String(localized: "Ask before closing a session"), subtitle: String(localized: "Confirm before closing a connected terminal."), isOn: !store.disableConformation) {
                store.disableConformation = !$0
            }

        case (0, 3):
            configureSwitch(cell, title: String(localized: "Remember recent servers"), subtitle: String(localized: "Listed under Quick Connect on Home."), isOn: store.storeRecent) {
                store.storeRecent = $0
            }

        case (0, 4):
            var cfg = cell.defaultContentConfiguration()
            cfg.text = String(localized: "App container")
            cfg.secondaryText = String(localized: "Files the app keeps, in the Files app.")
            cfg.secondaryTextProperties.color = .rxInkSecondary
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator

        // MARK: Sync (WebDAV; the section's SwiftUI form is hosted as one cell)

        case (1, 0):
            cell.selectionStyle = .none
            cell.backgroundColor = .clear
            cell.contentConfiguration = UIHostingConfiguration {
                WebDAVSyncSettings()
            }
            .margins(.all, 0)

        // MARK: Connection & Monitor

        case (2, 0):
            cell.selectionStyle = .none
            let stepper = UIStepper()
            stepper.minimumValue = 2
            stepper.maximumValue = 30
            stepper.value = Double(store.timeout)
            var cfg = UIListContentConfiguration.subtitleCell()
            cfg.text = String(localized: "Connection timeout: \(store.timeout) s")
            cfg.secondaryText = String(localized: "How long to wait for a server before giving up.")
            cfg.secondaryTextProperties.color = .rxInkSecondary
            cell.contentConfiguration = cfg
            stepper.addAction(UIAction { [weak self, weak stepper] _ in
                guard let stepper else { return }
                store.timeout = Int(stepper.value)
                self?.tableView.reloadRows(at: [indexPath], with: .none)
            }, for: .valueChanged)
            cell.accessoryView = stepper

        case (2, 1):
            let count = KnownHosts.shared.count
            var cfg = UIListContentConfiguration.subtitleCell()
            cfg.text = String(localized: "Saved host keys (\(count))")
            cfg.secondaryText = String(localized: "Tap to forget all saved host keys.")
            cfg.secondaryTextProperties.color = .rxInkSecondary
            cfg.textProperties.color = count > 0 ? .rxDanger : .rxInkTertiary
            cell.contentConfiguration = cfg
            cell.selectionStyle = count > 0 ? .default : .none

        case (2, 2):
            configureSwitch(cell, title: String(localized: "Live server status"), subtitle: String(localized: "Show live load, CPU, memory, disk and traffic on cards."), isOn: LiveStatusCenter.shared.isEnabled) {
                LiveStatusCenter.shared.isEnabled = $0
            }

        case (2, 3):
            let current = max(3, store.monitorInterval)
            var cfg = UIListContentConfiguration.valueCell()
            cfg.text = String(localized: "Monitor refresh")
            cfg.secondaryText = String(localized: "Every \(current) s")
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator

        // MARK: Terminal (Ghostty)

        case (3, 0):
            var cfg = cell.defaultContentConfiguration()
            cfg.text = String(localized: "Ghostty Terminal Settings")
            cfg.secondaryText = String(localized: "Text, Colors, Cursor, Window, Input, Keyboard, Advanced")
            cfg.secondaryTextProperties.color = .rxInkSecondary
            cfg.image = UIImage(systemName: "terminal")
            cfg.imageProperties.tintColor = .rxAccent
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator

        // MARK: About

        case (4, 0):
            cell.selectionStyle = .none
            var cfg = UIListContentConfiguration.valueCell()
            cfg.text = String(localized: "Version")
            cfg.secondaryText = appVersion
            cell.contentConfiguration = cfg

        case (4, 1):
            var cfg = cell.defaultContentConfiguration()
            cfg.text = String(localized: "Source Code")
            cfg.secondaryText = "github.com/missuo/tamio"
            cfg.secondaryTextProperties.color = .rxAccent
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator

        case (4, 2):
            var cfg = cell.defaultContentConfiguration()
            cfg.text = String(localized: "App Log")
            cfg.secondaryText = String(localized: "Diagnostics for reporting a problem.")
            cfg.secondaryTextProperties.color = .rxInkSecondary
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator

        case (4, 3):
            var cfg = cell.defaultContentConfiguration()
            cfg.text = String(localized: "License")
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator

        // MARK: Acknowledgements

        case (5, 0):
            cell.selectionStyle = .none
            var cfg = UIListContentConfiguration.subtitleCell()
            cfg.text = String(localized: "Contributors")
            cfg.secondaryText = "@mizorewww · @missuo · @Lakr233 · @sarkrui · @delete-cloud · @SukkaW · @thedavidweng · @FahimFBA · @pengpercy · @NyaMisty · @FaiChou"
            cfg.secondaryTextProperties.numberOfLines = 0
            cell.contentConfiguration = cfg

        case (5, 1):
            cell.selectionStyle = .none
            var cfg = UIListContentConfiguration.subtitleCell()
            cfg.text = String(localized: "Originally created by")
            cfg.secondaryText = "Lakr Aream (@Lakr233) with @__oquery, @zlind0, @unixzii, @82flex and @xnth97."
            cfg.secondaryTextProperties.numberOfLines = 0
            cell.contentConfiguration = cfg

        default:
            cell.selectionStyle = .none
            var cfg = UIListContentConfiguration.subtitleCell()
            cfg.text = String(localized: "Terminal")
            cfg.secondaryText = "Ghostty and its configuration catalog (MIT, Ghostty contributors)."
            cfg.secondaryTextProperties.numberOfLines = 0
            cell.contentConfiguration = cfg
        }
        return cell
    }

    private func configureSwitch(_ cell: UITableViewCell, title: String, subtitle: String, isOn: Bool, onChange: @escaping (Bool) -> Void) {
        cell.selectionStyle = .none
        var cfg = UIListContentConfiguration.subtitleCell()
        cfg.text = title
        cfg.secondaryText = subtitle
        cfg.secondaryTextProperties.color = .rxInkSecondary
        cfg.secondaryTextProperties.numberOfLines = 0
        cell.contentConfiguration = cfg
        let sw = UISwitch()
        sw.onTintColor = .rxAccentSolid
        sw.isOn = isOn
        sw.addAction(UIAction { [weak sw] _ in
            guard let sw else { return }
            onChange(sw.isOn)
        }, for: .valueChanged)
        cell.accessoryView = sw
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch (indexPath.section, indexPath.row) {
        case (0, 4):
            UIBridge.openFileContainer()
        case (2, 1):
            guard KnownHosts.shared.count > 0 else { return }
            UIBridge.requiresConfirmation(message: String(localized: "Forget all saved host keys?")) { [weak self] ok in
                guard ok else { return }
                KnownHosts.shared.forgetAll()
                self?.tableView.reloadRows(at: [indexPath], with: .none)
            }
        case (2, 3):
            let sheet = UIAlertController(title: String(localized: "Refresh Interval"), message: nil, preferredStyle: .actionSheet)
            for s in intervals {
                sheet.addAction(UIAlertAction(title: String(localized: "Every \(s) s"), style: .default) { [weak self] _ in
                    TamioStore.shared.monitorInterval = s
                    self?.tableView.reloadRows(at: [indexPath], with: .none)
                })
            }
            sheet.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
            sheet.popoverPresentationController?.sourceView = tableView.cellForRow(at: indexPath)
            present(sheet, animated: true)
        case (3, 0):
            let vc = UIKitGhosttySettingsListViewController { size in
                if let size {
                    TamioStore.shared.terminalFontSize = Int(size.rounded())
                }
            }
            navigationController?.pushViewController(vc, animated: true)
        case (4, 1):
            if let url = URL(string: "https://github.com/missuo/tamio") {
                UIBridge.open(url: url)
            }
        case (4, 2):
            navigationController?.pushViewController(LogViewController(), animated: true)
        case (4, 3):
            navigationController?.pushViewController(LicenseViewController(), animated: true)
        default: break
        }
    }
}
