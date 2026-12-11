import Foundation
import AVFoundation
import MediaPlayer
import Combine

/// Native audio player: AVPlayer + AVAudioSession + Now Playing + remote commands.
@MainActor
final class PlayerEngine: ObservableObject {
    static let shared = PlayerEngine()

    @Published private(set) var current: Video?
    @Published private(set) var isPlaying = false
    @Published private(set) var position: Double = 0
    @Published private(set) var duration: Double = 0
    @Published var queue: [Video] = []
    @Published var isExpanded = false
    @Published var repeatMode: RepeatMode = .off
    @Published var isShuffled = false
    /// Set when the tapped track has no hosted audio file.
    @Published var unavailable: Video?
    @Published var volume: Float = 1.0 {
        didSet { player.volume = volume }
    }

    enum RepeatMode { case off, all, one }

    /// Exposed so the video surface can attach an AVPlayerLayer.
    let player = AVPlayer()
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var cancellables = Set<AnyCancellable>()
    private var lastHistorySave: Date?

    /// True when the current item is a real video file (not synthesised audio).
    var isVideo: Bool { current?.file != nil }

    /// True when the current item can actually be streamed from our host.
    var canPlay: Bool { current?.streamURL != nil }

    /// True when the current item is played through the YouTube embed.
    var usesEmbed: Bool {
        guard let current else { return false }
        return current.streamURL == nil && !(current.sourceId?.isEmpty ?? true)
    }

    private init() {
        configureSession()
        setupRemoteCommands()
        addPeriodicObserver()
        observeInterruptions()
    }

    // MARK: - Session

    private func configureSession() {
        do {
            let s = AVAudioSession.sharedInstance()
            try s.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetoothA2DP])
            try s.setActive(true)
        } catch {
            NSLog("XY audio session: %@", error.localizedDescription)
        }
    }

    private func observeInterruptions() {
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let self,
                  let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            Task { @MainActor in
                if type == .ended {
                    self.configureSession()
                    let opts = (note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt)
                        .map { AVAudioSession.InterruptionOptions(rawValue: $0) }
                    if opts?.contains(.shouldResume) ?? true { self.resume() }
                }
            }
        }
    }

    // MARK: - Playback

    func play(_ video: Video, queue newQueue: [Video]? = nil) {
        if let newQueue { queue = newQueue }
        if queue.isEmpty { queue = [video] }
        if !queue.contains(where: { $0.id == video.id }) { queue.insert(video, at: 0) }

        current = video
        position = 0
        duration = Double(video.duration)

        guard let url = video.streamURL else {
            // No hosted file. If the track has a YouTube source the player
            // screen renders the official embed instead, so this is not an
            // error — only flag it when there is nothing to play at all.
            player.pause()
            isPlaying = false
            unavailable = (video.sourceId?.isEmpty ?? true) ? video : nil
            updateNowPlaying()
            return
        }
        unavailable = nil

        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 5
        player.replaceCurrentItem(with: item)
        player.play()
        isPlaying = true
        configureSession()
        updateNowPlaying()
        observeEnd(of: item)
    }

    func toggle() { isPlaying ? pause() : resume() }

    func pause() {
        player.pause()
        isPlaying = false
        updateNowPlaying()
        if let current {
            let pos = position, dur = duration
            Task { await APIClient.shared.recordHistory(videoId: current.id, position: pos, duration: dur) }
        }
    }

    func resume() {
        guard current != nil else { return }
        player.play()
        isPlaying = true
        configureSession()
        updateNowPlaying()
    }

    func seek(to seconds: Double) {
        let t = CMTime(seconds: max(0, seconds), preferredTimescale: 600)
        player.seek(to: t, toleranceBefore: .zero, toleranceAfter: .zero)
        position = seconds
        updateNowPlaying()
    }

    func setVolume(_ value: Float) {
        volume = max(0, min(1, value))
    }

    func seek(progress: Double) {
        guard duration > 0 else { return }
        seek(to: progress * duration)
    }

    func next() {
        guard let current, let idx = queue.firstIndex(where: { $0.id == current.id }) else { return }
        guard !queue.isEmpty else { return }

        if isShuffled, queue.count > 1 {
            var pick = idx
            while pick == idx { pick = Int.random(in: 0..<queue.count) }
            play(queue[pick])
            return
        }

        let nextIdx = idx + 1
        if nextIdx < queue.count {
            play(queue[nextIdx])
        } else if repeatMode != .off, let first = queue.first {
            play(first)
        }
    }

    func previous() {
        guard let current, let idx = queue.firstIndex(where: { $0.id == current.id }) else { return }
        if position > 3 { seek(to: 0); return }
        if idx > 0 {
            play(queue[idx - 1])
        } else if repeatMode != .off, let last = queue.last {
            play(last)
        } else {
            seek(to: 0)
        }
    }

    func stop() {
        player.pause()
        player.replaceCurrentItem(with: nil)
        current = nil
        isPlaying = false
        position = 0
        duration = 0
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        if #available(iOS 16.1, *) { LiveActivityBridge.shared.end() }
    }

    // MARK: - Observers

    private func addPeriodicObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self else { return }
            Task { @MainActor in
                self.position = time.seconds.isFinite ? time.seconds : 0
                if let d = self.player.currentItem?.duration.seconds, d.isFinite, d > 0 {
                    self.duration = d
                }
                self.maybeRecordHistory()
            }
        }
    }

    /// Push progress to the backend at most every 15s, like the website does.
    private func maybeRecordHistory() {
        guard isPlaying, let current else { return }
        let now = Date()
        if let last = lastHistorySave, now.timeIntervalSince(last) < 15 { return }
        lastHistorySave = now
        let pos = position, dur = duration
        Task { await APIClient.shared.recordHistory(videoId: current.id, position: pos, duration: dur) }
    }

    private func observeEnd(of item: AVPlayerItem) {
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.repeatMode == .one {
                    self.seek(to: 0); self.resume()
                } else {
                    self.next()
                }
            }
        }
    }

    // MARK: - Now Playing / remote

    private func updateNowPlaying() {
        guard let current else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: current.title,
            MPMediaItemPropertyArtist: ContentStore.shared.channel(current.channelId)?.name ?? current.uploader,
            MPMediaItemPropertyAlbumTitle: "玄音台",
            MPNowPlayingInfoPropertyElapsedPlaybackTime: position,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue
        ]
        if duration > 0 { info[MPMediaItemPropertyPlaybackDuration] = duration }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info

        if #available(iOS 16.1, *) {
            LiveActivityBridge.shared.sync(
                video: current,
                channelName: ContentStore.shared.channel(current.channelId)?.name ?? current.uploader,
                isPlaying: isPlaying,
                position: position,
                duration: duration
            )
        }
    }

    private func setupRemoteCommands() {
        let c = MPRemoteCommandCenter.shared()
        c.playCommand.isEnabled = true
        c.pauseCommand.isEnabled = true
        c.togglePlayPauseCommand.isEnabled = true
        c.nextTrackCommand.isEnabled = true
        c.previousTrackCommand.isEnabled = true
        c.changePlaybackPositionCommand.isEnabled = true

        c.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }
        c.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        c.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.toggle() }
            return .success
        }
        c.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.next() }
            return .success
        }
        c.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.previous() }
            return .success
        }
        c.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let e = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            Task { @MainActor in self?.seek(to: e.positionTime) }
            return .success
        }
    }
}


