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
                DynamicIslandExpandedRegion(.leading) {
                    BaguaSeal(isPlaying: context.state.isPlaying, size: 34)
                        .padding(.leading, 2)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.state.title)
                            .font(.caption).bold()
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(context.state.artist)
                            .font(.caption2)
                            .foregroundStyle(XY.violetGlow.opacity(0.75))
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    HStack(spacing: 10) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                        Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(XY.violetGlow)
                            .shadow(color: XY.violet.opacity(0.9), radius: 6)
                        Image(systemName: "forward.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(.trailing, 2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        ProgressBar(progress: context.state.progress)
                        HStack {
                            Text(timeText(context.state.progress, context.state.duration))
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.5))
                            Spacer(minLength: 0)
                            Text(durationText(context.state.duration))
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                BaguaSeal(isPlaying: context.state.isPlaying, size: 20)
            } compactTrailing: {
                Waveform(isPlaying: context.state.isPlaying, bars: 4)
                    .frame(width: 26, height: 16)
            } minimal: {
                BaguaSeal(isPlaying: context.state.isPlaying, size: 18)
            }
            .keylineTint(XY.violet)
        }
    }

    private func timeText(_ progress: Double, _ duration: Double) -> String {
        guard duration > 0 else { return "0:00" }
        return format(duration * max(0, min(1, progress)))
    }

    private func durationText(_ duration: Double) -> String {
        guard duration > 0 else { return "--:--" }
        return format(duration)
    }

    private func format(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

// MARK: - Bagua seal (rotating ring + trigram ticks)

struct BaguaSeal: View {
    var isPlaying: Bool
    var size: CGFloat = 24

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: !isPlaying)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let spin = isPlaying ? Angle.degrees(t.truncatingRemainder(dividingBy: 12) / 12 * 360) : .zero
            let pulse = isPlaying ? 0.55 + 0.45 * abs(sin(t * 1.6)) : 0.35

            ZStack {
                Circle()
                    .strokeBorder(
                        AngularGradient(
                            colors: [XY.violet, XY.violetGlow, XY.violetDeep, XY.violet],
                            center: .center
                        ),
                        lineWidth: max(1.2, size * 0.075)
                    )
                    .rotationEffect(spin)
                    .shadow(color: XY.violet.opacity(pulse), radius: size * 0.28)

                ForEach(0..<8, id: \.self) { i in
                    Capsule()
                        .fill(XY.violetGlow.opacity(0.55 + 0.35 * pulse))
                        .frame(width: max(1, size * 0.055), height: size * 0.16)
                        .offset(y: -size * 0.36)
                        .rotationEffect(.degrees(Double(i) * 45))
                }

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [XY.violetGlow, XY.violetDeep],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.3
                        )
                    )
                    .frame(width: size * 0.42, height: size * 0.42)
                    .shadow(color: XY.violet.opacity(pulse), radius: size * 0.2)
            }
            .frame(width: size, height: size)
        }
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
            BaguaSeal(isPlaying: context.state.isPlaying, size: 46)

            VStack(alignment: .leading, spacing: 4) {
                Text(context.state.title)
                    .font(.subheadline).bold()
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(context.state.artist)
                    .font(.caption)
                    .foregroundStyle(XY.violetGlow.opacity(0.8))
                    .lineLimit(1)
                ProgressBar(progress: context.state.progress)
                    .padding(.top, 4)
            }

            Spacer(minLength: 0)

            HStack(spacing: 14) {
                Image(systemName: "backward.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(XY.violetGlow)
                    .shadow(color: XY.violet.opacity(0.9), radius: 8)
                Image(systemName: "forward.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(16)
    }
}
