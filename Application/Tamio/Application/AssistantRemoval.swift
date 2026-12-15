//
//  AssistantRemoval.swift
//  Tamio (macOS)
//
//  The in-app AI assistant is gone, and what it left behind goes with it: its
//  conversations and attachments under Application Support, its preferences in
//  UserDefaults, and the API keys it kept in the Keychain. Agents work on the
//  servers through the MCP server instead; nothing here is read again.
//

import Foundation
import Security

enum AssistantRemoval {
    /// Set once the leftovers are deleted, so later launches touch nothing.
    private static let doneKey = "sb.moe.tamio.assistant.removed"

    /// The assistant's own preferences: its providers, the one in use, Apple
    /// Private Cloud Compute, cross-session memory, the token budget and the
    /// imported skills.
    private static let defaultsKeys = [
        "sb.moe.tamio.ai.providers.v1",
        "sb.moe.tamio.ai.activeSelection.v1",
        "sb.moe.tamio.ai.pccEnabled.v1",
        "sb.moe.tamio.ai.crossSessionMemory",
        "sb.moe.tamio.ai.contextTokenBudget",
        "sb.moe.tamio.ai.skills.v1",
    ]

    /// The assistant's providers were the only items this service held, so
    /// the whole service goes, whatever accounts it kept keys under.
    private static let keychainService = "sb.moe.tamio.ai.apikeys"

    /// Runs at launch; a later launch does nothing.
    static func runOnce() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: doneKey) else { return }
        defaults.set(true, forKey: doneKey)

        for key in defaultsKeys {
            defaults.removeObject(forKey: key)
        }

        if let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let folder = support
                .appendingPathComponent(Bundle.main.bundleIdentifier ?? "sb.moe.tamio", isDirectory: true)
                .appendingPathComponent("TamioAssistant", isDirectory: true)
            try? FileManager.default.removeItem(at: folder)
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
        ]
        SecItemDelete(query as CFDictionary)
    }
}
