import SwiftUI

/// Play queue / playlist for the current playback session.
struct QueueSheet: View {
    @ObservedObject private var player = PlayerEngine.shared
    @ObservedObject private var store = ContentStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if player.queue.isEmpty {
                    empty(L("player.queueEmpty"), L("player.queueEmptyHint"))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            header
                            ForEach(Array(player.queue.enumerated()), id: \.element.id) { index, video in
                                row(video, index: index)
                            }
                        }
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(YTM.bg)
            .navigationTitle(L("player.queue"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !player.queue.isEmpty {
                        Button(L("player.clearQueue")) {
                            player.queue = []
                            player.stop()
                        }
                        .foregroundStyle(.red)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L("player.nowPlaying"))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(YTM.violetBright)
            Text(player.current?.title ?? "—")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(YTM.text)
                .lineLimit(2)
            Text(L("player.queueCount", player.queue.count))
                .font(.system(size: 12))
                .foregroundStyle(YTM.textDim)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func row(_ video: Video, index: Int) -> some View {
        let isCurrent = player.current?.id == video.id
        return Button {
            player.play(video, queue: player.queue)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    if isCurrent {
                        Image(systemName: player.isPlaying ? "waveform" : "pause.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(YTM.violetBright)
                    } else {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(YTM.textFaint)
                    }
                }
                .frame(width: 22)

                Thumb(url: video.thumbURL, corner: 6)
                    .frame(width: 64)
                    .overlay(alignment: .bottomTrailing) {
                        DurationBadge(text: video.durationText).padding(3)
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text(video.title)
                        .font(.system(size: 13, weight: isCurrent ? .bold : .semibold))
                        .foregroundStyle(isCurrent ? YTM.violetBright : YTM.text)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text(store.channel(video.channelId)?.name ?? video.uploader)
                        .font(.system(size: 11))
                        .foregroundStyle(YTM.textDim)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
