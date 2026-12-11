import SwiftUI
import AVFoundation

/// Now-playing screen. Plain vertical layout with fixed-size controls so it
/// renders reliably whether presented as an overlay or a sheet.
struct PlayerView: View {
    @ObservedObject private var player = PlayerEngine.shared
    @ObservedObject private var store = ContentStore.shared
    @ObservedObject private var api = APIClient.shared
    @ObservedObject private var presenter = PlayerPresenter.shared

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
            // Artwork takes the largest square that still leaves room for the
            // controls, so the screen is filled without ever overflowing.
            let art = max(120, min(geo.size.width - 40, geo.size.height * 0.40))

            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
                    topBar

                    Spacer(minLength: 8)

                    stage(size: art)

                    Spacer(minLength: 8)

                    if let missing = player.unavailable {
                        unavailableBanner(missing)
                    }

                    titleBlock
                    timeline
                    transport
                    actionBar
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
            }
        }
        .sheet(isPresented: $showComments) {
            if let id = video?.id { CommentsSheet(videoId: id) }
        }
        .sheet(isPresented: $showQueue) { QueueSheet() }
        .sheet(isPresented: $showLyrics) {
            if let v = video { LyricsSheet(video: v) }
        }
    }

    // MARK: - Stage

    /// Shows the video surface for hosted files, the official YouTube embed
    /// for indexed tracks, and the artwork as a fallback.
    @ViewBuilder
    private func stage(size: CGFloat) -> some View {
        if let v = video, v.file != nil, player.canPlay {
            VideoSurface(player: player.player)
                .frame(width: size, height: size)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
        } else if let sourceId = video?.sourceId, !sourceId.isEmpty {
            YouTubeEmbedView(sourceId: sourceId, autoplay: true)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
        } else {
            artwork(size: size)
        }
    }

    // MARK: - Artwork

    private func artwork(size: CGFloat) -> some View {
        AsyncImage(url: video?.thumbURL) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else if phase.error != nil {
                Image(systemName: "music.note")
                    .font(.system(size: 56))
                    .foregroundStyle(YTM.textFaint)
            } else {
                ProgressView().tint(YTM.textFaint)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button { presenter.dismiss() } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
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
                    .foregroundStyle(.white)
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
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
        }
    }

    // MARK: - Title

    private var titleBlock: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(video?.title ?? "—")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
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
                    .font(.system(size: 21))
                    .foregroundStyle(isFavorite ? YTM.violetBright : .white)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 16)
        .padding(.bottom, 10)
    }

    // MARK: - Timeline

    private var timeline: some View {
        VStack(spacing: 2) {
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
        .padding(.bottom, 6)
    }

    // MARK: - Transport

    private var transport: some View {
        HStack(spacing: 0) {
            Button { player.isShuffled.toggle() } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(player.isShuffled ? YTM.violetBright : YTM.textDim)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.plain)

            Button { player.previous() } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.plain)

            Button { player.toggle() } label: {
                ZStack {
                    Circle().fill(YTM.violet).frame(width: 64, height: 64)
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                        .offset(x: player.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, minHeight: 56)

            Button { player.next() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.plain)

            Button {
                player.repeatMode = player.repeatMode == .off ? .all : (player.repeatMode == .all ? .one : .off)
            } label: {
                Image(systemName: player.repeatMode == .one ? "repeat.1" : "repeat")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(player.repeatMode == .off ? YTM.textDim : YTM.violetBright)
                    .frame(maxWidth: .infinity, minHeight: 56)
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
        .padding(.top, 4)
    }

    private func barButton(_ icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(active ? YTM.violetBright : YTM.textDim)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Unavailable banner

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
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .frame(height: 30)
                    .background(YTM.violet, in: Capsule())
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(YTM.surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.top, 10)
    }

    private func timeText(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds)
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}
