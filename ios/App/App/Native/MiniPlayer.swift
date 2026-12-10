import SwiftUI

/// YouTube Music mini player: sits directly above the tab bar, tap to expand.
struct MiniPlayer: View {
    @EnvironmentObject private var player: PlayerEngine
    @EnvironmentObject private var store: ContentStore
    @State private var showPlayer = false

    var body: some View {
        if let video = player.current {
            VStack(spacing: 0) {
                progressLine
                HStack(spacing: 12) {
                    Thumb(url: video.thumbURL, corner: 6, aspect: 1)
                        .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(video.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(YTM.text)
                            .lineLimit(1)
                        Text(store.channel(video.channelId)?.name ?? video.uploader)
                            .font(.system(size: 11))
                            .foregroundStyle(YTM.textDim)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)

                    Button { player.toggle() } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(YTM.text)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)

                    Button { player.next() } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(YTM.text)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .frame(height: 60)
            }
            .background(YTM.surface)
            .contentShape(Rectangle())
            .onTapGesture { showPlayer = true }
            .sheet(isPresented: $showPlayer) { PlayerView() }
        }
    }

    private var progressLine: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(YTM.divider)
                Rectangle()
                    .fill(YTM.violet)
                    .frame(width: player.duration > 0
                           ? geo.size.width * min(1, max(0, player.position / player.duration))
                           : 0)
            }
        }
        .frame(height: 2)
    }
}
