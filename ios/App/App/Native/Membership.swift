import Foundation
import Combine

/// Membership tiers. The free tier can stream everything that has hosted
/// audio; premium unlocks lossless playback, offline caching and ad-free
/// listening. Everything is stored on-device — there is no billing server.
enum MembershipTier: String, Codable, CaseIterable, Identifiable {
    case free
    case premium
    case lifetime

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .free: return "member.tier.free"
        case .premium: return "member.tier.premium"
        case .lifetime: return "member.tier.lifetime"
        }
    }

    var priceKey: String {
        switch self {
        case .free: return "member.price.free"
        case .premium: return "member.price.premium"
        case .lifetime: return "member.price.lifetime"
        }
    }

    /// Rank used for entitlement comparisons.
    var rank: Int {
        switch self {
        case .free: return 0
        case .premium: return 1
        case .lifetime: return 2
        }
    }

    var isPaid: Bool { self != .free }
}

/// What a tier is allowed to do.
struct MembershipEntitlements {
    var lossless: Bool
    var offline: Bool
    var adFree: Bool
    var unlimitedSkips: Bool
    var lyrics: Bool

    static func forTier(_ tier: MembershipTier) -> MembershipEntitlements {
        switch tier {
        case .free:
            return MembershipEntitlements(
                lossless: false, offline: false, adFree: false,
                unlimitedSkips: false, lyrics: true
            )
        case .premium:
            return MembershipEntitlements(
                lossless: true, offline: true, adFree: true,
                unlimitedSkips: true, lyrics: true
            )
        case .lifetime:
            return MembershipEntitlements(
                lossless: true, offline: true, adFree: true,
                unlimitedSkips: true, lyrics: true
            )
        }
    }
}

/// Local membership state.
///
/// A real deployment would validate receipts against a store; this build keeps
/// the entitlement on-device so the open-source app has no billing dependency.
@MainActor
final class Membership: ObservableObject {
    static let shared = Membership()

    @Published private(set) var tier: MembershipTier = .free
    @Published private(set) var expiresAt: Date?

    private let defaults = UserDefaults.standard
    private let tierKey = "xy.member.tier"
    private let expiryKey = "xy.member.expiry"

    private init() { load() }

    var entitlements: MembershipEntitlements { .forTier(tier) }
    var isPremium: Bool { tier.isPaid }

    /// True when a paid tier has lapsed and should be treated as free.
    var isActive: Bool {
        guard tier.isPaid else { return false }
        guard let expiresAt else { return true }
        return expiresAt > Date()
    }

    var effectiveTier: MembershipTier { isActive ? tier : .free }

    func subscribe(_ newTier: MembershipTier) {
        tier = newTier
        switch newTier {
        case .free:
            expiresAt = nil
        case .premium:
            expiresAt = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        case .lifetime:
            expiresAt = nil
        }
        save()
    }

    func cancel() {
        tier = .free
        expiresAt = nil
        save()
    }

    private func load() {
        tier = MembershipTier(rawValue: defaults.string(forKey: tierKey) ?? "") ?? .free
        if let stamp = defaults.object(forKey: expiryKey) as? Date {
            expiresAt = stamp
        }
    }

    private func save() {
        defaults.set(tier.rawValue, forKey: tierKey)
        if let expiresAt {
            defaults.set(expiresAt, forKey: expiryKey)
        } else {
            defaults.removeObject(forKey: expiryKey)
        }
    }
}
