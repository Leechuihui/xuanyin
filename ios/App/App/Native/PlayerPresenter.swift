import SwiftUI
import Combine

/// Single source of truth for presenting the now-playing screen.
///
/// Presenting from one stable place avoids the SwiftUI pitfall where a sheet
/// attached to a view that re-renders frequently (the player publishes its
/// position twice a second) gets dismissed or never appears.
@MainActor
final class PlayerPresenter: ObservableObject {
    static let shared = PlayerPresenter()

    @Published var isPresented = false

    private init() {}

    func present() {
        guard !isPresented else { return }
        isPresented = true
    }

    func dismiss() {
        isPresented = false
    }
}


