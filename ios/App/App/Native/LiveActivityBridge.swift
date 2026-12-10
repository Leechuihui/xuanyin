import Foundation
import ActivityKit

/// Drives the Dynamic Island / lock-screen Live Activity from the native player.
@available(iOS 16.1, *)
@MainActor
final class LiveActivityBridge {
    static let shared = LiveActivityBridge()

    private var activity: Activity<PlayerActivityAttributes>?
    private var lastSignature = ""

    private init() {}

    func sync(video: Video?, channelName: String, isPlaying: Bool, position: Double, duration: Double) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        guard let video else {
            end()
            return
        }

        let progress = duration > 0 ? max(0, min(1, position / duration)) : 0
        let signature = "\(video.id)|\(isPlaying)|\(Int(progress * 100))|\(Membership.shared.isActive)"
        guard signature != lastSignature else { return }
        lastSignature = signature

        let state = PlayerActivityAttributes.ContentState(
            title: video.title,
            artist: channelName,
            isPlaying: isPlaying,
            progress: progress,
            duration: duration,
            artwork: video.thumbURL?.absoluteString ?? "",
            isPremium: Membership.shared.isActive
        )

        if let activity {
            Task { await activity.update(.init(state: state, staleDate: nil)) }
        } else {
            do {
                activity = try Activity.request(
                    attributes: PlayerActivityAttributes(videoId: video.id),
                    content: .init(state: state, staleDate: nil),
                    pushType: nil
                )
            } catch {
                NSLog("XY live activity start: %@", error.localizedDescription)
            }
        }
    }

    func end() {
        guard let activity else { return }
        self.activity = nil
        lastSignature = ""
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }
}
