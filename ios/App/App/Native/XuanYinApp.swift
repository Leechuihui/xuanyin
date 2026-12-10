import SwiftUI

/// Native SwiftUI shell — YouTube Music layout, 玄音台 content.
struct XuanYinApp: View {
    @StateObject private var store = ContentStore.shared
    @StateObject private var player = PlayerEngine.shared
    @StateObject private var api = APIClient.shared
    @StateObject private var localizer = Localizer.shared

    /// Screenshot / UI-test hook: `XY_DEMO_PLAYER=1` renders the player directly.
    private var isDemoPlayer: Bool {
        ProcessInfo.processInfo.environment["XY_DEMO_PLAYER"] == "1"
            || ProcessInfo.processInfo.arguments.contains("-xyDemoPlayer")
    }

    var body: some View {
        Group {
            if isDemoPlayer {
                PlayerView()
            } else {
                RootView()
            }
        }
        .environmentObject(store)
        .environmentObject(player)
        .environmentObject(api)
        .environmentObject(localizer)
        .preferredColorScheme(.dark)
        .tint(YTM.violet)
        .task {
            if isDemoPlayer, let v = store.videos.first(where: { $0.file != nil }) {
                player.play(v, queue: Array(store.videos.prefix(6)))
            }
            await api.refresh()
        }
    }
}
