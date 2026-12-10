import Foundation
import Combine

// MARK: - DTOs

struct XYUser: Codable, Identifiable, Hashable {
    var id: String
    var username: String
    var email: String?
    var role: String?
    var avatar: String?
    var createdAt: String?

    var isAdmin: Bool { role == "admin" }
}

struct XYCounts: Codable, Hashable {
    var history: Int
    var favorites: Int
}

struct FavoriteItem: Codable, Hashable {
    var videoId: String
    var at: String?
}

struct HistoryItem: Codable, Hashable {
    var videoId: String
    var position: Int?
    var duration: Int?
    var at: String?
}

struct SubscriptionItem: Codable, Hashable {
    var channelId: String
    var at: String?
}

struct NotificationItem: Codable, Identifiable, Hashable {
    var id: String
    var kind: String?
    var body: String?
    var read: Bool?
    var at: String?
}

struct CommentItem: Codable, Identifiable, Hashable {
    var id: String
    var body: String
    var username: String?
    var at: String?
}

struct APIError: LocalizedError {
    let status: Int
    let code: String
    let message: String
    var errorDescription: String? { message }
}

// MARK: - Local store

/// Local-only account and library store.
///
/// This build ships without any backend: accounts, favourites, history and
/// subscriptions are persisted on-device with `UserDefaults`. The public API
/// mirrors what a remote client would expose, so swapping in a real service
/// later only means replacing the bodies below.
@MainActor
final class APIClient: ObservableObject {
    static let shared = APIClient()

    @Published private(set) var user: XYUser?
    @Published private(set) var counts = XYCounts(history: 0, favorites: 0)
    @Published private(set) var favorites: Set<String> = []
    @Published private(set) var subscriptions: Set<String> = []
    @Published private(set) var unread = 0
    @Published private(set) var isReady = false

    private let defaults = UserDefaults.standard
    private let accountsKey = "xy.local.accounts"
    private let sessionKey = "xy.local.session"
    private let favoritesKey = "xy.local.favorites"
    private let historyKey = "xy.local.history"
    private let subscriptionsKey = "xy.local.subscriptions"

    private init() {}

    var isLoggedIn: Bool { user != nil }

    // MARK: Session

    func refresh() async {
        if let name = defaults.string(forKey: sessionKey) {
            user = XYUser(id: name, username: name, email: nil, role: nil, avatar: nil, createdAt: nil)
        } else {
            user = nil
        }
        favorites = Set(defaults.stringArray(forKey: favoritesKey) ?? [])
        subscriptions = Set(defaults.stringArray(forKey: subscriptionsKey) ?? [])
        counts = XYCounts(history: historyItemsSync().count, favorites: favorites.count)
        isReady = true
    }

    func login(account: String, password: String, remember: Bool) async throws {
        let name = account.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            throw APIError(status: 400, code: "empty", message: L("auth.account"))
        }
        var accounts = defaults.dictionary(forKey: accountsKey) as? [String: String] ?? [:]
        if let stored = accounts[name] {
            guard stored == password else {
                throw APIError(status: 401, code: "bad_password", message: L("auth.badPassword"))
            }
        } else {
            accounts[name] = password
            defaults.set(accounts, forKey: accountsKey)
        }
        defaults.set(name, forKey: sessionKey)
        await refresh()
    }

    func register(username: String, email: String, password: String) async throws {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.count >= 3 else {
            throw APIError(status: 400, code: "short_username", message: L("auth.shortUsername"))
        }
        guard password.count >= 8 else {
            throw APIError(status: 400, code: "short_password", message: L("auth.shortPassword"))
        }
        var accounts = defaults.dictionary(forKey: accountsKey) as? [String: String] ?? [:]
        guard accounts[name] == nil else {
            throw APIError(status: 409, code: "exists", message: L("auth.exists"))
        }
        accounts[name] = password
        defaults.set(accounts, forKey: accountsKey)
        defaults.set(name, forKey: sessionKey)
        await refresh()
    }

    func logout() async {
        defaults.removeObject(forKey: sessionKey)
        user = nil
        favorites = []
        subscriptions = []
        counts = XYCounts(history: 0, favorites: 0)
        unread = 0
    }

    // MARK: Library

    func loadUserData() async { await refresh() }

    func favoriteIds() async -> [String] { Array(favorites) }

    func historyItems(limit: Int = 60) async -> [HistoryItem] {
        Array(historyItemsSync().prefix(limit))
    }

    private func historyItemsSync() -> [HistoryItem] {
        guard let raw = defaults.array(forKey: historyKey) as? [[String: Any]] else { return [] }
        return raw.compactMap { dict in
            guard let id = dict["videoId"] as? String else { return nil }
            return HistoryItem(
                videoId: id,
                position: dict["position"] as? Int,
                duration: dict["duration"] as? Int,
                at: dict["at"] as? String
            )
        }
    }

    func subscriptionIds() async -> [String] { Array(subscriptions) }

    func notifications() async -> [NotificationItem] { [] }

    func comments(videoId: String) async -> [CommentItem] { [] }

    // MARK: Mutations

    func toggleFavorite(_ videoId: String) async {
        if favorites.contains(videoId) { favorites.remove(videoId) } else { favorites.insert(videoId) }
        defaults.set(Array(favorites), forKey: favoritesKey)
        counts = XYCounts(history: counts.history, favorites: favorites.count)
    }

    func toggleSubscription(_ channelId: String) async {
        if subscriptions.contains(channelId) { subscriptions.remove(channelId) } else { subscriptions.insert(channelId) }
        defaults.set(Array(subscriptions), forKey: subscriptionsKey)
    }

    func toggleLike(_ videoId: String) async {}

    func recordHistory(videoId: String, position: Double, duration: Double) async {
        var items = historyItemsSync().filter { $0.videoId != videoId }
        items.insert(
            HistoryItem(
                videoId: videoId,
                position: Int(position.rounded()),
                duration: Int(duration.rounded()),
                at: ISO8601DateFormatter().string(from: Date())
            ),
            at: 0
        )
        let capped = items.prefix(200)
        let raw: [[String: Any]] = capped.map { item in
            var dict: [String: Any] = ["videoId": item.videoId]
            if let p = item.position { dict["position"] = p }
            if let d = item.duration { dict["duration"] = d }
            if let at = item.at { dict["at"] = at }
            return dict
        }
        defaults.set(raw, forKey: historyKey)
        counts = XYCounts(history: capped.count, favorites: favorites.count)
    }

    func clearHistory() async {
        defaults.removeObject(forKey: historyKey)
        counts = XYCounts(history: 0, favorites: counts.favorites)
    }

    func deleteHistory(_ videoId: String) async {
        let items = historyItemsSync().filter { $0.videoId != videoId }
        let raw: [[String: Any]] = items.map { item in
            var dict: [String: Any] = ["videoId": item.videoId]
            if let p = item.position { dict["position"] = p }
            if let d = item.duration { dict["duration"] = d }
            if let at = item.at { dict["at"] = at }
            return dict
        }
        defaults.set(raw, forKey: historyKey)
        counts = XYCounts(history: items.count, favorites: counts.favorites)
    }

    func addComment(videoId: String, body: String) async -> Bool { false }

    func markNotificationsRead() async { unread = 0 }
}
