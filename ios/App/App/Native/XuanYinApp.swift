import SwiftUI

/// Native SwiftUI shell — YouTube Music layout, 玄音台 content.
///
/// Views read the shared singletons directly, so sheets and full-screen covers
/// always have their dependencies without relying on environment propagation.
/// This root deliberately does **not** observe `PlayerEngine`: the player
/// publishes its position twice a second, and a root that re-renders that often
/// cancels any sheet it presents.
struct XuanYinApp: View {
    @ObservedObject private var presenter = PlayerPresenter.shared

    /// Screenshot / UI-test hook: `XY_DEMO_PLAYER=1` opens the player directly.
    private var isDemoPlayer: Bool {
        ProcessInfo.processInfo.environment["XY_DEMO_PLAYER"] == "1"
            || ProcessInfo.processInfo.arguments.contains("-xyDemoPlayer")
    }

    /// Opens the player on a YouTube-indexed track so the embed can be checked.
    private var isDemoEmbed: Bool {
        ProcessInfo.processInfo.arguments.contains("-xyDemoEmbed")
    }

    var body: some View {
        RootView()
            .preferredColorScheme(.dark)
            .tint(YTM.violet)
            .task {
                if isDemoEmbed,
                   let v = ContentStore.shared.videos.first(where: {
                       $0.file == nil && !($0.sourceId?.isEmpty ?? true)
                   }) {
                    PlayerEngine.shared.play(v, queue: [v])
                    try? await Task.sleep(nanoseconds: 900_000_000)
                    presenter.present()
                } else if isDemoPlayer,
                   let v = ContentStore.shared.videos.first(where: { $0.file != nil }) {
                    PlayerEngine.shared.play(v, queue: Array(ContentStore.shared.videos.prefix(6)))
                    try? await Task.sleep(nanoseconds: 900_000_000)
                    presenter.present()
                }
                await APIClient.shared.refresh()
            }
    }
}
