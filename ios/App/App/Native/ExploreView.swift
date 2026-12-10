import SwiftUI

/// YouTube Music "Explore" tab: mood/genre tiles plus new-release shelves.
struct ExploreView: View {
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var player: PlayerEngine
    @State private var showPlayer = false

    private let moods: [(String, String)] = [
        ("explore.mood.quiet", "leaf"), ("explore.mood.sleep", "moon.zzz"),
        ("explore.mood.focus", "brain.head.profile"), ("explore.mood.tao", "flame"),
        ("explore.mood.chant", "hands.sparkles"), ("explore.mood.folk", "music.quarternote.3")
    ]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(L("explore.title"))
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(YTM.text)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)

                moodGrid
                    .padding(.bottom, 26)

                ForEach(Array(store.categories.enumerated()), id: \.offset) { _, cat in
                    let list = store.videos(in: cat.id)
                    if !list.isEmpty {
                        ShelfRow(title: cat.name, videos: Array(list.prefix(12))) { video in
                            player.play(video, queue: list)
                            showPlayer = true
                        }
                    }
                }

                Color.clear.frame(height: 24)
            }
        }
        .background(YTM.bg)
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showPlayer) { PlayerView() }
    }

    private var moodGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
            spacing: 12
        ) {
            ForEach(moods, id: \.0) { mood in
                HStack {
                    Text(L(mood.0))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(YTM.text)
                    Spacer(minLength: 0)
                    Image(systemName: mood.1)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(YTM.text.opacity(0.4))
                }
                .padding(.horizontal, 14)
                .frame(height: 76)
                .background(YTM.surfaceHigh, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(.horizontal, 16)
    }
}
