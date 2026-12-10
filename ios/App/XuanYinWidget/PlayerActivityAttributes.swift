import Foundation
import ActivityKit

/// Shared between the app and the widget extension.
@available(iOS 16.1, *)
struct PlayerActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var title: String
        var artist: String
        var isPlaying: Bool
        var progress: Double
        var duration: Double = 0
        /// Absolute artwork URL, resolved by the app before starting the activity.
        var artwork: String = ""
        /// Membership badge shown next to the artist when the listener is premium.
        var isPremium: Bool = false
    }
    var videoId: String
}
