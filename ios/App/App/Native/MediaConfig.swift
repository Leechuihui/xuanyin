import Foundation

/// Runtime media-server configuration.
///
/// The open-source build ships with no hard-coded host. Point the app at your
/// own media server once in Settings and playback works; the value is stored
/// locally and never leaves the device.
enum MediaConfig {
    static let key = "xy.mediaBase"

    /// Base URL without a trailing slash, e.g. `https://media.example.com`.
    static var base: String {
        let raw = UserDefaults.standard.string(forKey: key) ?? ""
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        return trimmed.hasSuffix("/") ? String(trimmed.dropLast()) : trimmed
    }

    static var isConfigured: Bool { !base.isEmpty }

    static func setBase(_ value: String) {
        UserDefaults.standard.set(value.trimmingCharacters(in: .whitespacesAndNewlines), forKey: key)
    }
}
