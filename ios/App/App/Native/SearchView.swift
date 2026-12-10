import SwiftUI

/// YouTube Music search: big title, search field, then results list.
struct SearchView: View {
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @State private var query = ""
    @State private var showPlayer = false

    private var results: [Video] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return [] }
        return store.videos.filter {
            $0.title.localizedCaseInsensitiveContains(q)
                || $0.uploader.localizedCaseInsensitiveContains(q)
                || $0.tags.contains { $0.localizedCaseInsensitiveContains(q) }
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(L("search.title"))
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(YTM.text)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 14)

                searchField
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)

                if query.isEmpty {
                    browseGrid
                } else if results.isEmpty {
                    Text(L("search.empty", query))
                        .font(.system(size: 14))
                        .foregroundStyle(YTM.textDim)
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                } else {
                    ForEach(results) { video in
                        Button {
                            player.play(video, queue: results)
                            showPlayer = true
                        } label: {
                            VideoListRow(video: video)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Color.clear.frame(height: 24)
            }
        }
        .background(YTM.bg)
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showPlayer) { PlayerView() }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(YTM.textDim)
            TextField(L("search.placeholder"), text: $query)
                .font(.system(size: 15))
                .foregroundStyle(YTM.text)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(YTM.textDim)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 46)
        .background(YTM.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var browseGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("search.browse"))
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(YTM.text)
                .padding(.horizontal, 16)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(store.categories) { cat in
                    Button { query = cat.name } label: {
                        HStack {
                            Text(cat.name)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(YTM.text)
                            Spacer(minLength: 0)
                            Text(cat.glyph)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(YTM.text.opacity(0.35))
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 76)
                        .background(YTM.surfaceHigh, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

/// Compact horizontal row used in search results and queue lists.
struct VideoListRow: View {
    let video: Video
    @EnvironmentObject private var store: ContentStore

    var body: some View {
        HStack(spacing: 12) {
            Thumb(url: video.thumbURL, corner: 8)
                .frame(width: 120)
                .overlay(alignment: .bottomTrailing) {
                    DurationBadge(text: video.durationText).padding(4)
                }
            VStack(alignment: .leading, spacing: 3) {
                Text(video.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(store.channel(video.channelId)?.name ?? video.uploader)
                    .font(.system(size: 12))
                    .foregroundStyle(YTM.textDim)
                    .lineLimit(1)
                Text(video.viewsText)
                    .font(.system(size: 12))
                    .foregroundStyle(YTM.textFaint)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "ellipsis")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(YTM.textDim)
                .frame(width: 36, height: 44)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
