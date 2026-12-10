import SwiftUI

/// YouTube Music home: greeting header, filter chips, then horizontal shelves.
struct HomeView: View {
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @EnvironmentObject private var api: APIClient
    @State private var selectedCategory: String? = nil
    @State private var showPlayer = false
    @State private var showAccount = false

    private var rows: [(String, [Video])] {
        if let cat = selectedCategory {
            let list = store.videos(in: cat)
            return list.isEmpty ? [] : [(store.categories.first { $0.id == cat }?.name ?? "", list)]
        }
        return store.homeRows
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: []) {
                header
                chips
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    ShelfRow(title: row.0, videos: row.1) { video in
                        player.play(video, queue: row.1)
                        showPlayer = true
                    }
                }
                Color.clear.frame(height: 24)
            }
        }
        .background(YTM.bg)
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showPlayer) { PlayerView() }
        .sheet(isPresented: $showAccount) { AccountView() }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text(L("home.title"))
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(YTM.text)
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(YTM.text)
            Button { showAccount = true } label: {
                if let user = api.user {
                    ZStack {
                        Circle().fill(YTM.surfaceHigh)
                        Text(String(user.username.prefix(1)).uppercased())
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(YTM.text)
                    }
                    .frame(width: 30, height: 30)
                } else {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(YTM.text)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private var chips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ChipButton(title: L("common.all"), active: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(store.categories) { cat in
                    ChipButton(title: cat.name, active: selectedCategory == cat.id) {
                        selectedCategory = cat.id
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
        .padding(.bottom, 18)
    }
}

struct ChipButton: View {
    let title: String
    let active: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(active ? YTM.onAccent : YTM.text)
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(active ? YTM.violet : YTM.chip, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// One shelf of cards. Collapsed = horizontal strip; expanded = full vertical grid.
struct ShelfRow: View {
    let title: String
    let videos: [Video]
    let onTap: (Video) -> Void

    @State private var expanded = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(YTM.text)
                Spacer(minLength: 8)
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                        expanded.toggle()
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(expanded ? L("common.collapse") : L("common.all"))
                            .font(.system(size: 13, weight: .semibold))
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(YTM.violetBright)
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(YTM.chip, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)

            if expanded {
                LazyVGrid(columns: columns, spacing: 18) {
                    ForEach(videos) { video in
                        Button { onTap(video) } label: {
                            VideoCard(video: video, width: nil)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 12) {
                        ForEach(videos) { video in
                            Button { onTap(video) } label: {
                                VideoCard(video: video)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .scrollIndicators(.hidden)
                .transition(.opacity)
            }
        }
        .padding(.bottom, 26)
    }
}

struct VideoCard: View {
    let video: Video
    /// nil = fill the available width (grid mode).
    var width: CGFloat? = 168

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Thumb(url: video.thumbURL, corner: 10)
                .frame(width: width)
                .overlay(alignment: .bottomTrailing) {
                    DurationBadge(text: video.durationText)
                        .padding(6)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(video.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(video.uploader)
                    .font(.system(size: 12))
                    .foregroundStyle(YTM.textDim)
                    .lineLimit(1)
            }
            .frame(width: width, alignment: .leading)
        }
        .frame(width: width)
    }
}
