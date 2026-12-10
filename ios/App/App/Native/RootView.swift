import SwiftUI

enum Tab: Int, CaseIterable {
    case home, explore, library, search, settings

    var titleKey: String {
        switch self {
        case .home: return "tab.home"
        case .explore: return "tab.explore"
        case .library: return "tab.library"
        case .search: return "tab.search"
        case .settings: return "tab.settings"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house"
        case .explore: return "safari"
        case .library: return "square.stack"
        case .search: return "magnifyingglass"
        case .settings: return "gearshape"
        }
    }

    var iconFilled: String {
        switch self {
        case .home: return "house.fill"
        case .explore: return "safari.fill"
        case .library: return "square.stack.fill"
        case .search: return "magnifyingglass"
        case .settings: return "gearshape.fill"
        }
    }
}

/// Root shell: content area + mini player + bottom tab bar, all in one fixed stack.
struct RootView: View {
    // Deliberately does NOT observe PlayerEngine: it publishes position twice a
    // second, and a view that re-renders that often cancels its own sheet.
    @ObservedObject private var presenter = PlayerPresenter.shared
    @State private var tab: Tab = RootView.initialTab()

    /// Supports `-xyTab home|explore|library|search|settings` for screenshots and UI tests.
    static func initialTab() -> Tab {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-xyTab"), i + 1 < args.count else { return .home }
        switch args[i + 1] {
        case "explore": return .explore
        case "library": return .library
        case "search": return .search
        case "settings": return .settings
        default: return .home
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ZStack {
                    switch tab {
                    case .home: HomeView()
                    case .explore: ExploreView()
                    case .library: LibraryView()
                    case .search: SearchView()
                    case .settings: SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                MiniPlayer()
                tabBar
            }
            .background(YTM.bg)
            .ignoresSafeArea(.keyboard, edges: .bottom)

            // The player is an overlay, not a sheet. A sheet attached to a view
            // that re-renders twice a second (the player publishes position)
            // gets cancelled before it can appear.
            if presenter.isPresented {
                PlayerView()
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.22), value: presenter.isPresented)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.rawValue) { item in
                Button {
                    if tab == item { return }
                    tab = item
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab == item ? item.iconFilled : item.icon)
                            .font(.system(size: 21, weight: tab == item ? .semibold : .regular))
                        Text(L(item.titleKey))
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundStyle(tab == item ? YTM.violetBright : YTM.textDim)
                    .frame(maxWidth: .infinity)
                    .frame(height: YTM.navHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .background(YTM.bg)
        .overlay(alignment: .top) {
            Rectangle().fill(YTM.divider).frame(height: 0.5)
        }
    }
}
