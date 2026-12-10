import Foundation

/// Runtime media-server configuration.
///
/// The open-source build ships with no hard-coded host. A build may supply a
/// default through a gitignored `MediaDefaults.plist`; users can always
/// override it in Settings. The value never leaves the device.
enum MediaConfig {
    static let key = "xy.mediaBase"

    /// Optional build-time default from `MediaDefaults.plist` (not committed).
    private static var bundledDefault: String {
        guard let url = Bundle.main.url(forResource: "MediaDefaults", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil),
              let dict = plist as? [String: Any],
              let value = dict["base"] as? String
        else { return "" }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Base URL without a trailing slash, e.g. `https://media.example.com`.
    static var base: String {
        // An empty stored value (e.g. saved from a blank field) must fall back
        // to the bundled default rather than disabling playback.
        let stored = UserDefaults.standard.string(forKey: key) ?? ""
        let raw = stored.isEmpty ? bundledDefault : stored
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        return trimmed.hasSuffix("/") ? String(trimmed.dropLast()) : trimmed
    }

    static var isConfigured: Bool { !base.isEmpty }

    static func setBase(_ value: String) {
        UserDefaults.standard.set(value.trimmingCharacters(in: .whitespacesAndNewlines), forKey: key)
    }
}
