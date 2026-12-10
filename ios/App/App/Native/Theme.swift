import SwiftUI

/// YouTube Music visual language, recolored to the 玄音台 violet palette.
enum YTM {
    // Canvas
    static let bg = Color(red: 0.012, green: 0.012, blue: 0.012)
    static let surface = Color(red: 0.11, green: 0.11, blue: 0.11)
    static let surfaceHigh = Color(red: 0.16, green: 0.16, blue: 0.16)
    static let chip = Color(red: 0.153, green: 0.153, blue: 0.153)

    // Text
    static let text = Color.white
    static let textDim = Color(red: 0.667, green: 0.667, blue: 0.667)
    static let textFaint = Color(red: 0.443, green: 0.443, blue: 0.443)
    static let divider = Color(red: 0.165, green: 0.165, blue: 0.165)

    // Violet accent — sampled from the reference image (#6E3063)
    static let violet = Color(red: 110/255, green: 48/255, blue: 99/255)
    static let violetLight = Color(red: 146/255, green: 100/255, blue: 138/255)
    static let violetBright = Color(red: 183/255, green: 152/255, blue: 177/255)
    static let violetDeep = Color(red: 0.16, green: 0.06, blue: 0.14)

    /// Primary accent used for filled buttons, active chips, progress.
    static let accent = violet
    /// Text drawn on top of an accent-filled surface.
    static let onAccent = Color.white

    static let navHeight: CGFloat = 56
    static let miniHeight: CGFloat = 64
}

extension View {
    func ytmCard() -> some View {
        self.background(YTM.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// AsyncImage with a stable placeholder so rows never jump.
struct Thumb: View {
    let url: URL?
    var corner: CGFloat = 8
    var aspect: CGFloat = 16.0 / 9.0

    var body: some View {
        Color(red: 0.13, green: 0.13, blue: 0.13)
            .aspectRatio(aspect, contentMode: .fit)
            .overlay {
                AsyncImage(url: url, transaction: .init(animation: .easeOut(duration: 0.18))) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else if phase.error != nil {
                        Image(systemName: "music.note")
                            .font(.system(size: 22))
                            .foregroundStyle(YTM.textFaint)
                    } else {
                        ProgressView().tint(YTM.textFaint)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .clipped()
    }
}

/// Small duration badge drawn over a thumbnail.
struct DurationBadge: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(.black.opacity(0.78), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}
