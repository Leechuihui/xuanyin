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
    }
    var videoId: String
}
