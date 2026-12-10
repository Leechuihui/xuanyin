import SwiftUI

/// Lyrics / transcript panel. The site ships no timed lyric data, so this
/// shows the track description plus any bracketed lines as lyric-style text.
struct LyricsSheet: View {
    let video: Video
    @ObservedObject private var store = ContentStore.shared
    @Environment(\.dismiss) private var dismiss

    private var lines: [String] {
        video.description
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(video.title)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(YTM.text)
                        Text(store.channel(video.channelId)?.name ?? video.uploader)
                            .font(.system(size: 13))
                            .foregroundStyle(YTM.violetBright)
                    }

                    if lines.isEmpty {
                        empty(L("player.noLyrics"), L("player.noLyricsHint"))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                                Text(line)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundStyle(YTM.text.opacity(0.92))
                                    .lineSpacing(4)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }

                    if !video.tags.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L("player.tags"))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(YTM.textDim)
                            FlowTags(tags: video.tags)
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(YTM.bg)
            .navigationTitle(L("player.lyrics"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Simple wrapping tag row.
struct FlowTags: View {
    let tags: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(YTM.text)
                    .padding(.horizontal, 12)
                    .frame(height: 28)
                    .background(YTM.chip, in: Capsule())
            }
        }
    }
}
