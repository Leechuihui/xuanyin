import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Palette

private enum XY {
    /// #6E3063 — the app's primary violet.
    static let violet = Color(red: 110/255, green: 48/255, blue: 99/255)
    /// #92648A — secondary.
    static let violetDeep = Color(red: 146/255, green: 100/255, blue: 138/255)
    /// #B798B1 — highlight / glow.
    static let violetGlow = Color(red: 183/255, green: 152/255, blue: 177/255)
    static let ink = Color(red: 0.02, green: 0.01, blue: 0.02)
    static let gold = Color(red: 0.85, green: 0.72, blue: 0.42)
}

// MARK: - Widget

struct PlayerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PlayerActivityAttributes.self) { context in
            LockScreenPlayer(context: context)
                .activityBackgroundTint(XY.ink)
                .activitySystemActionForegroundColor(XY.violetGlow)
        } dynamicIsland: { context in
            DynamicIsland {
                // Leading: album art with a violet ring.
                DynamicIslandExpandedRegion(.leading) {
                    Artwork(url: context.state.artwork, size: 52, isPlaying: context.state.isPlaying)
                        .padding(.leading, 4)
                        .padding(.top, 2)
                }

                // Center: title, artist and premium badge.
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(context.state.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        HStack(spacing: 5) {
                            Text(context.state.artist)
                                .font(.system(size: 11))
                                .foregroundStyle(XY.violetGlow.opacity(0.85))
                                .lineLimit(1)

                            if context.state.isPremium {
                                PremiumBadge()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Trailing: transport controls.
                DynamicIslandExpandedRegion(.trailing) {
                    HStack(spacing: 14) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))

                        ZStack {
                            Circle()
                                .fill(XY.violet)
                                .frame(width: 34, height: 34)
                                .shadow(color: XY.violet.opacity(0.8), radius: 8)
                            Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                                .offset(x: context.state.isPlaying ? 0 : 1)
                        }

                        Image(systemName: "forward.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(.trailing, 4)
                }

                // Bottom: progress bar with elapsed / remaining.
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 5) {
                        ProgressBar(progress: context.state.progress)
                        HStack {
                            Text(elapsedText(context.state))
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.55))
                            Spacer(minLength: 0)
                            Text(remainingText(context.state))
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 2)
                }
            } compactLeading: {
                // Compact: small artwork with a live ring.
                Artwork(url: context.state.artwork, size: 22, isPlaying: context.state.isPlaying)
            } compactTrailing: {
                Waveform(isPlaying: context.state.isPlaying, bars: 4)
                    .frame(width: 28, height: 16)
            } minimal: {
                // Minimal: just the seal, tinted by playback state.
                ZStack {
                    Circle()
                        .fill(XY.violet.opacity(context.state.isPlaying ? 0.9 : 0.4))
                        .frame(width: 20, height: 20)
                    Image(systemName: context.state.isPlaying ? "waveform" : "pause.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .keylineTint(XY.violet)
        }
    }

    private func elapsedText(_ state: PlayerActivityAttributes.ContentState) -> String {
        guard state.duration > 0 else { return "0:00" }
        return format(state.duration * max(0, min(1, state.progress)))
    }

    private func remainingText(_ state: PlayerActivityAttributes.ContentState) -> String {
        guard state.duration > 0 else { return "--:--" }
        let left = state.duration * (1 - max(0, min(1, state.progress)))
        return "-" + format(left)
    }

    private func format(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%d:%02d", m, s)
    }
}

// MARK: - Artwork

/// Album art with a violet ring that pulses while playing.
struct Artwork: View {
    var url: String
    var size: CGFloat
    var isPlaying: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0, paused: !isPlaying)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let pulse = isPlaying ? 0.45 + 0.55 * abs(sin(t * 1.4)) : 0.3

            ZStack {
                if let link = URL(string: url), !url.isEmpty {
                    AsyncImage(url: link) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        } else {
                            placeholder
                        }
                    }
                } else {
                    placeholder
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [XY.violetGlow, XY.violet],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: max(1, size * 0.045)
                    )
                    .opacity(pulse)
            )
            .shadow(color: XY.violet.opacity(pulse * 0.8), radius: size * 0.18)
        }
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [XY.violetDeep, XY.violet],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: "music.note")
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
        }
    }
}

// MARK: - Premium badge

struct PremiumBadge: View {
    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: "crown.fill")
                .font(.system(size: 7, weight: .bold))
            Text("PRO")
                .font(.system(size: 7, weight: .heavy))
        }
        .foregroundStyle(XY.ink)
        .padding(.horizontal, 4)
        .padding(.vertical, 1.5)
        .background(
            LinearGradient(
                colors: [XY.gold, XY.violetGlow],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: Capsule()
        )
    }
}

// MARK: - Waveform

/// Jumping particle bars driven by a sine wave.
struct Waveform: View {
    var isPlaying: Bool
    var bars: Int = 4

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 15.0, paused: !isPlaying)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(alignment: .center, spacing: 2) {
                ForEach(0..<bars, id: \.self) { i in
                    let phase = Double(i) * 1.1
                    let amp = isPlaying ? (0.22 + 0.78 * abs(sin(t * 3.4 + phase))) : 0.22
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [XY.violetGlow, XY.violet],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 2.5, height: 16 * amp)
                        .shadow(color: XY.violet.opacity(0.7), radius: 2)
                }
            }
            .frame(maxHeight: .infinity)
        }
    }
}

// MARK: - Progress bar

struct ProgressBar: View {
    var progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.14))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [XY.violet, XY.violetGlow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, min(1, progress)) * geo.size.width)
                    .shadow(color: XY.violet.opacity(0.8), radius: 4)
            }
        }
        .frame(height: 4)
    }
}

// MARK: - Lock screen

struct LockScreenPlayer: View {
    let context: ActivityViewContext<PlayerActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            Artwork(url: context.state.artwork, size: 56, isPlaying: context.state.isPlaying)

            VStack(alignment: .leading, spacing: 4) {
                Text(context.state.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                HStack(spacing: 5) {
                    Text(context.state.artist)
                        .font(.system(size: 12))
                        .foregroundStyle(XY.violetGlow.opacity(0.85))
                        .lineLimit(1)
                    if context.state.isPremium {
                        PremiumBadge()
                    }
                }

                ProgressBar(progress: context.state.progress)
                    .padding(.top, 3)
            }

            Spacer(minLength: 0)

            HStack(spacing: 14) {
                Image(systemName: "backward.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))

                ZStack {
                    Circle()
                        .fill(XY.violet)
                        .frame(width: 38, height: 38)
                        .shadow(color: XY.violet.opacity(0.8), radius: 8)
                    Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .offset(x: context.state.isPlaying ? 0 : 1)
                }

                Image(systemName: "forward.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(16)
    }
}
