import SwiftUI
import AVFoundation

/// Now-playing screen. Every row has an explicit height so the controls can
/// never be compressed or pushed off-screen; only the stage flexes.
struct PlayerView: View {
    @EnvironmentObject private var player: PlayerEngine
    @EnvironmentObject private var store: ContentStore
    @EnvironmentObject private var api: APIClient
    @Environment(\.dismiss) private var dismiss

    @State private var scrubbing = false
    @State private var scrubValue: Double = 0
    @State private var showComments = false
    @State private var showQueue = false
    @State private var showLyrics = false

    private var video: Video? { player.current }

    private var isFavorite: Bool {
        guard let id = video?.id else { return false }
        return api.favorites.contains(id)
    }

    var body: some View {
        GeometryReader { geo in
            // Artwork takes a fixed share of the screen; the controls sit
            // directly beneath it and the leftover space goes to the bottom,
            // so there is never a gap in the middle.
            let artSide = min(geo.size.width - 40, geo.size.height * 0.42)

            ZStack {
                background
                VStack(spacing: 0) {
                    topBar
                        .frame(height: 44)

                    stage
                        .frame(width: artSide, height: artSide)
                        .clipped()
                        .padding(.top, 8)

                    if let missing = player.unavailable {
                        unavailableBanner(missing)
                    }

                    titleBlock
                    timeline
                    transport
                    actionBar

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            }
        }
        .background(YTM.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
        .sheet(isPresented: $showComments) {
            if let id = video?.id { CommentsSheet(videoId: id) }
        }
        .sheet(isPresented: $showQueue) { QueueSheet() }
        .sheet(isPresented: $showLyrics) {
            if let v = video { LyricsSheet(video: v) }
        }
    }

    /// Shown when the tapped track has no hosted audio file.
    private func unavailableBanner(_ video: Video) -> some View {
        VStack(spacing: 8) {
            Label(L("player.noAudio"), systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(YTM.violetBright)

            Text(L("player.noAudioHint"))
                .font(.system(size: 11))
                .foregroundStyle(YTM.textDim)
                .multilineTextAlignment(.center)

            if let yt = video.youtubeURL {
                Link(destination: yt) {
                    HStack(spacing: 5) {
                        Image(systemName: "play.rectangle.fill")
                        Text(L("player.openInYouTube"))
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(YTM.onAccent)
                    .padding(.horizontal, 14)
                    .frame(height: 30)
                    .background(YTM.violet, in: Capsule())
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(YTM.surface.opacity(0.85), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.top, 8)
    }

    // MARK: - Stage

    private var stage: some View {
        AsyncImage(url: video?.thumbURL) { phase in
            if let image = phase.image {
                image.resizable().scaledToFit()
            } else if phase.error != nil {
                Image(systemName: "music.note")
                    .font(.system(size: 44))
                    .foregroundStyle(YTM.textFaint)
            } else {
                ProgressView().tint(YTM.textFaint)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.55), radius: 22, y: 10)
    }

    private var background: some View {
        ZStack {
            YTM.bg
            if let url = video?.thumbURL {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                            .blur(radius: 60)
                            .opacity(0.32)
                    }
                }
                .ignoresSafeArea()
            }
            LinearGradient(
                colors: [.black.opacity(0.3), .black.opacity(0.85), YTM.bg],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 1) {
                Text(L("player.nowPlaying"))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(YTM.textDim)
                Text("玄音台")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(YTM.text)
            }

            Spacer()

            Menu {
                Button(L("player.lyrics"), systemImage: "text.alignleft") { showLyrics = true }
                Button(L("player.queue"), systemImage: "list.bullet") { showQueue = true }
                Button(L("player.comments"), systemImage: "text.bubble") { showComments = true }
                Divider()
                if let v = video, let yt = v.youtubeURL {
                    Link(destination: yt) {
                        Label(L("player.openInYouTube"), systemImage: "play.rectangle")
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .frame(width: 44, height: 44)
            }
        }
    }

    // MARK: - Title

    private var titleBlock: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(video?.title ?? "—")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(YTM.text)
                    .lineLimit(2)
                Text(store.channel(video?.channelId ?? "")?.name ?? video?.uploader ?? "")
                    .font(.system(size: 13))
                    .foregroundStyle(YTM.textDim)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Button {
                guard let id = video?.id else { return }
                Task { await api.toggleFavorite(id) }
            } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(isFavorite ? YTM.violetBright : YTM.text)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Timeline

    private var timeline: some View {
        VStack(spacing: 0) {
            Slider(
                value: Binding(
                    get: { scrubbing ? scrubValue : (player.duration > 0 ? player.position / player.duration : 0) },
                    set: { scrubValue = $0 }
                ),
                in: 0...1,
                onEditingChanged: { editing in
                    if editing {
                        scrubbing = true
                        scrubValue = player.duration > 0 ? player.position / player.duration : 0
                    } else {
                        player.seek(progress: scrubValue)
                        scrubbing = false
                    }
                }
            )
            .tint(YTM.violet)

            HStack {
                Text(timeText(scrubbing ? scrubValue * player.duration : player.position))
                Spacer()
                Text("-" + timeText(max(0, player.duration - (scrubbing ? scrubValue * player.duration : player.position))))
            }
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(YTM.textDim)
        }
    }

    // MARK: - Transport

    private var transport: some View {
        HStack(spacing: 0) {
            Button { player.isShuffled.toggle() } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(player.isShuffled ? YTM.violetBright : YTM.textDim)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)

            Button { player.previous() } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)

            Button { player.toggle() } label: {
                ZStack {
                    Circle().fill(YTM.violet).frame(width: 62, height: 62)
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundStyle(YTM.onAccent)
                        .offset(x: player.isPlaying ? 0 : 2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)

            Button { player.next() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(YTM.text)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)

            Button {
                player.repeatMode = player.repeatMode == .off ? .all : (player.repeatMode == .all ? .one : .off)
            } label: {
                Image(systemName: player.repeatMode == .one ? "repeat.1" : "repeat")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(player.repeatMode == .off ? YTM.textDim : YTM.violetBright)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Action bar

    private var actionBar: some View {
        HStack(spacing: 0) {
            barButton("text.alignleft", active: showLyrics) { showLyrics = true }
            barButton("text.bubble", active: false) { showComments = true }
            barButton("list.bullet", active: false) { showQueue = true }
            barButton(isFavorite ? "heart.fill" : "heart", active: isFavorite) {
                guard let id = video?.id else { return }
                Task { await api.toggleFavorite(id) }
            }
        }
    }

    private func barButton(_ icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(active ? YTM.violetBright : YTM.textDim)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func timeText(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds)
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}
