import SwiftUI

/// YouTube Music "Library" tab: playlists, channels, downloads.
struct LibraryView: View {
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @EnvironmentObject private var api: APIClient
    @State private var showPlayer = false
    @State private var showFavorites = false
    @State private var showHistory = false
    @State private var showNotifications = false
    @State private var selectedPlaylist: Playlist?
    @State private var selectedChannel: Channel?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(L("library.title"))
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(YTM.text)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 18)

                quickFilters
                    .padding(.bottom, 22)

                mineSection
                    .padding(.bottom, 22)

                if !store.playlists.isEmpty {
                    sectionTitle(L("library.playlists"))
                    ForEach(store.playlists) { pl in
                        Button { selectedPlaylist = pl } label: {
                            PlaylistRow(playlist: pl)
                        }
                        .buttonStyle(.plain)
                    }
                }

                sectionTitle(L("library.channels"))
                ForEach(store.channels) { ch in
                    Button { selectedChannel = ch } label: {
                        ChannelRow(channel: ch, count: store.videos(byChannel: ch.id).count)
                    }
                    .buttonStyle(.plain)
                }

                Color.clear.frame(height: 24)
            }
        }
        .background(YTM.bg)
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showPlayer) { PlayerView() }
        .sheet(isPresented: $showFavorites) { FavoritesView() }
        .sheet(isPresented: $showHistory) { HistoryView() }
        .sheet(isPresented: $showNotifications) { NotificationsView() }
        .sheet(item: $selectedPlaylist) { PlaylistDetailView(playlist: $0) }
        .sheet(item: $selectedChannel) { ChannelDetailView(channel: $0) }
    }

    private var mineSection: some View {
        VStack(spacing: 0) {
            mineRow(L("library.favorites"), "star", count: api.counts.favorites) { showFavorites = true }
            Divider().overlay(YTM.divider).padding(.leading, 52)
            mineRow(L("library.history"), "clock.arrow.circlepath", count: api.counts.history) { showHistory = true }
            Divider().overlay(YTM.divider).padding(.leading, 52)
            mineRow(L("library.notifications"), "bell", count: api.unread) { showNotifications = true }
        }
        .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func mineRow(_ title: String, _ icon: String, count: Int, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundStyle(YTM.textDim)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 15))
                    .foregroundStyle(YTM.text)
                Spacer(minLength: 0)
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(YTM.textDim)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(YTM.textFaint)
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var quickFilters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(["library.filter.playlists", "library.filter.songs", "library.filter.albums", "library.filter.artists", "library.filter.downloaded"], id: \.self) { t in
                    Text(L(t))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(t == "library.filter.playlists" ? YTM.onAccent : YTM.text)
                        .padding(.horizontal, 14)
                        .frame(height: 32)
                        .background(t == "library.filter.playlists" ? YTM.violet : YTM.chip, in: Capsule())
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
    }

    private func sectionTitle(_ t: String) -> some View {
        Text(t)
            .font(.system(size: 19, weight: .bold))
            .foregroundStyle(YTM.text)
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 10)
    }
}

struct PlaylistRow: View {
    let playlist: Playlist
    @EnvironmentObject private var store: ContentStore

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(YTM.surfaceHigh)
                Image(systemName: "music.note.list")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(YTM.textDim)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 3) {
                Text(playlist.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .lineLimit(1)
                Text(L("library.playlistMeta", playlist.videoIds.count))
                    .font(.system(size: 12))
                    .foregroundStyle(YTM.textDim)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(YTM.textDim)
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

struct ChannelRow: View {
    let channel: Channel
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(YTM.surfaceHigh)
                Text(channel.glyph)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(YTM.text)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 3) {
                Text(channel.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .lineLimit(1)
                Text(L("library.channelMeta", count))
                    .font(.system(size: 12))
                    .foregroundStyle(YTM.textDim)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }
}
