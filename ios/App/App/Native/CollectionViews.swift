import SwiftUI

/// Favourites / history / notifications, all driven by the live backend.
struct FavoritesView: View {
    @EnvironmentObject private var api: APIClient
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @Environment(\.dismiss) private var dismiss
    @State private var ids: [String] = []
    @State private var loading = true
    @State private var showPlayer = false

    private var videos: [Video] { ids.compactMap { store.video($0) } }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView().tint(YTM.textDim)
                } else if videos.isEmpty {
                    empty(L("favorites.empty"), L("favorites.emptyHint"))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(videos) { v in
                                Button {
                                    player.play(v, queue: videos)
                                    showPlayer = true
                                } label: { VideoListRow(video: v) }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(YTM.bg)
            .navigationTitle(L("favorites.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .task { ids = await api.favoriteIds(); loading = false }
            .sheet(isPresented: $showPlayer) { PlayerView() }
        }
        .preferredColorScheme(.dark)
    }
}

struct HistoryView: View {
    @EnvironmentObject private var api: APIClient
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @Environment(\.dismiss) private var dismiss
    @State private var items: [HistoryItem] = []
    @State private var loading = true
    @State private var showPlayer = false

    private var videos: [Video] { items.compactMap { store.video($0.videoId) } }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView().tint(YTM.textDim)
                } else if videos.isEmpty {
                    empty(L("history.empty"), L("history.emptyHint"))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(videos) { v in
                                Button {
                                    player.play(v, queue: videos)
                                    showPlayer = true
                                } label: { VideoListRow(video: v) }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(YTM.bg)
            .navigationTitle(L("history.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !videos.isEmpty {
                        Button(L("common.clear")) {
                            Task {
                                await api.clearHistory()
                                items = []
                            }
                        }
                        .foregroundStyle(.red)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .task { items = await api.historyItems(); loading = false }
            .sheet(isPresented: $showPlayer) { PlayerView() }
        }
        .preferredColorScheme(.dark)
    }
}

struct NotificationsView: View {
    @EnvironmentObject private var api: APIClient
    @Environment(\.dismiss) private var dismiss
    @State private var items: [NotificationItem] = []
    @State private var loading = true

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView().tint(YTM.textDim)
                } else if items.isEmpty {
                    empty(L("notifications.empty"), L("notifications.emptyHint"))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(items) { n in
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: "bell.badge")
                                        .font(.system(size: 16))
                                        .foregroundStyle(YTM.textDim)
                                        .frame(width: 24)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(n.body ?? "")
                                            .font(.system(size: 14))
                                            .foregroundStyle(YTM.text)
                                            .multilineTextAlignment(.leading)
                                        if let at = n.at {
                                            Text(at)
                                                .font(.system(size: 11))
                                                .foregroundStyle(YTM.textFaint)
                                        }
                                    }
                                    Spacer(minLength: 0)
                                    if n.read == false {
                                        Circle().fill(.red).frame(width: 7, height: 7)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(YTM.bg)
            .navigationTitle(L("notifications.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .task {
                items = await api.notifications()
                await api.markNotificationsRead()
                loading = false
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Channel page: banner, subscribe button, video list.
struct ChannelDetailView: View {
    let channel: Channel
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var api: APIClient
    @EnvironmentObject private var player: PlayerEngine
    @Environment(\.dismiss) private var dismiss
    @State private var showPlayer = false

    private var videos: [Video] { store.videos(byChannel: channel.id) }
    private var subscribed: Bool { api.subscriptions.contains(channel.id) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack {
                        LinearGradient(
                            colors: [YTM.surfaceHigh, YTM.bg],
                            startPoint: .top, endPoint: .bottom
                        )
                        Text(channel.glyph)
                            .font(.system(size: 64, weight: .bold))
                            .foregroundStyle(YTM.text.opacity(0.18))
                    }
                    .frame(height: 150)

                    VStack(alignment: .leading, spacing: 10) {
                        Text(channel.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(YTM.text)
                        Text(L("channel.meta", channel.handle, videos.count))
                            .font(.system(size: 13))
                            .foregroundStyle(YTM.textDim)
                        Text(channel.description)
                            .font(.system(size: 13))
                            .foregroundStyle(YTM.textDim)
                            .lineLimit(3)

                        Button {
                            Task { await api.toggleSubscription(channel.id) }
                        } label: {
                            Text(subscribed ? L("channel.subscribed") : L("channel.subscribe"))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(subscribed ? YTM.text : YTM.onAccent)
                                .padding(.horizontal, 22)
                                .frame(height: 38)
                                .background(subscribed ? YTM.surfaceHigh : YTM.violet, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)

                    ForEach(videos) { v in
                        Button {
                            player.play(v, queue: videos)
                            showPlayer = true
                        } label: { VideoListRow(video: v) }
                        .buttonStyle(.plain)
                    }
                }
            }
            .background(YTM.bg)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .sheet(isPresented: $showPlayer) { PlayerView() }
        }
        .preferredColorScheme(.dark)
    }
}

/// Playlist page with a play-all header.
struct PlaylistDetailView: View {
    let playlist: Playlist
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @Environment(\.dismiss) private var dismiss
    @State private var showPlayer = false

    private var videos: [Video] { store.playlistVideos(playlist) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(playlist.title)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(YTM.text)
                        Text(playlist.desc)
                            .font(.system(size: 13))
                            .foregroundStyle(YTM.textDim)
                        Text(L("playlist.meta", videos.count, totalDuration))
                            .font(.system(size: 12))
                            .foregroundStyle(YTM.textFaint)

                        Button {
                            if let first = videos.first {
                                player.play(first, queue: videos)
                                showPlayer = true
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "play.fill")
                                Text(L("playlist.playAll"))
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(YTM.onAccent)
                            .padding(.horizontal, 22)
                            .frame(height: 38)
                            .background(YTM.violet, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)

                    ForEach(videos) { v in
                        Button {
                            player.play(v, queue: videos)
                            showPlayer = true
                        } label: { VideoListRow(video: v) }
                        .buttonStyle(.plain)
                    }
                }
            }
            .background(YTM.bg)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .sheet(isPresented: $showPlayer) { PlayerView() }
        }
        .preferredColorScheme(.dark)
    }

    private var totalDuration: String {
        let total = videos.reduce(0) { $0 + $1.duration }
        let h = total / 3600, m = (total % 3600) / 60
        return h > 0 ? "\(h) 小时 \(m) 分" : "\(m) 分钟"
    }
}

@ViewBuilder
func empty(_ title: String, _ subtitle: String) -> some View {
    VStack(spacing: 8) {
        Text(title)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(YTM.text)
        Text(subtitle)
            .font(.system(size: 13))
            .foregroundStyle(YTM.textDim)
            .multilineTextAlignment(.center)
    }
    .padding(.horizontal, 40)
}
