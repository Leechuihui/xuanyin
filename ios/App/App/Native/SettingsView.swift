import SwiftUI
import AVFoundation

/// Full settings screen: playback, audio, appearance, language, storage, account, about.
struct SettingsView: View {
    @ObservedObject private var player = PlayerEngine.shared
    @ObservedObject private var api = APIClient.shared
    @ObservedObject private var localizer = Localizer.shared
    @ObservedObject private var member = Membership.shared

    @AppStorage("xy.autoplay") private var autoplay = true
    @AppStorage("xy.backgroundAudio") private var backgroundAudio = true
    @AppStorage("xy.highQuality") private var highQuality = true
    @AppStorage("xy.showLyrics") private var showLyrics = true
    @AppStorage("xy.cellularStream") private var cellularStream = false
    @AppStorage("xy.sleepTimerMinutes") private var sleepTimerMinutes = 0

    @State private var showAuth = false
    @State private var showMembership = false
    @State private var confirmClearHistory = false
    @State private var confirmLogout = false
    @State private var cacheSize = "—"
    @State private var mediaBase = MediaConfig.base
    @State private var mediaSaved = false

    var body: some View {
        NavigationStack {
            List {
                playbackSection
                membershipSection
                audioSection
                mediaSection
                appearanceSection
                languageSection
                storageSection
                accountSection
                aboutSection
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(YTM.bg)
            .navigationTitle(L("settings.title"))
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAuth) { AuthSheet() }
            .sheet(isPresented: $showMembership) { MembershipView() }
            .confirmationDialog(L("history.clearConfirm"), isPresented: $confirmClearHistory, titleVisibility: .visible) {
                Button(L("common.clear"), role: .destructive) {
                    Task { await api.clearHistory() }
                }
                Button(L("common.cancel"), role: .cancel) {}
            }
            .confirmationDialog(L("account.logoutConfirm"), isPresented: $confirmLogout, titleVisibility: .visible) {
                Button(L("account.logout"), role: .destructive) {
                    Task { await api.logout() }
                }
                Button(L("common.cancel"), role: .cancel) {}
            }
            .task {
                cacheSize = Self.formattedCacheSize()
                // Screenshot / UI-test hook: `-xyMembership` opens the sheet.
                if ProcessInfo.processInfo.arguments.contains("-xyMembership") {
                    showMembership = true
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Sections

    private var playbackSection: some View {
        Section {
            Toggle(isOn: $autoplay) {
                Label(L("settings.autoplay"), systemImage: "play.circle")
            }
            Toggle(isOn: $backgroundAudio) {
                Label(L("settings.background"), systemImage: "waveform")
            }
            Picker(selection: $sleepTimerMinutes) {
                Text(L("settings.off")).tag(0)
                Text(L("settings.minutes", 15)).tag(15)
                Text(L("settings.minutes", 30)).tag(30)
                Text(L("settings.minutes", 45)).tag(45)
                Text(L("settings.minutes", 60)).tag(60)
            } label: {
                Label(L("settings.sleepTimer"), systemImage: "moon.zzz")
            }
            Picker(selection: Binding(
                get: { player.repeatMode },
                set: { player.repeatMode = $0 }
            )) {
                Text(L("settings.repeat.off")).tag(PlayerEngine.RepeatMode.off)
                Text(L("settings.repeat.all")).tag(PlayerEngine.RepeatMode.all)
                Text(L("settings.repeat.one")).tag(PlayerEngine.RepeatMode.one)
            } label: {
                Label(L("settings.repeat"), systemImage: "repeat")
            }
            Toggle(isOn: Binding(
                get: { player.isShuffled },
                set: { player.isShuffled = $0 }
            )) {
                Label(L("settings.shuffle"), systemImage: "shuffle")
            }
        } header: {
            Text(L("settings.playback"))
        }
        .tint(YTM.violet)
    }

    private var audioSection: some View {
        Section {
            Toggle(isOn: $highQuality) {
                Label(L("settings.highQuality"), systemImage: "hifispeaker")
            }
            Toggle(isOn: $cellularStream) {
                Label(L("settings.cellular"), systemImage: "antenna.radiowaves.left.and.right")
            }
            Button {
                player.setVolume(player.volume > 0 ? 0 : 1)
            } label: {
                Label(player.volume > 0 ? L("settings.mute") : L("settings.unmute"),
                      systemImage: player.volume > 0 ? "speaker.slash" : "speaker.wave.2")
            }
        } header: {
            Text(L("settings.audio"))
        }
        .tint(YTM.violet)
    }

    private var mediaSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                TextField("https://media.example.com", text: $mediaBase)
                    .font(.system(size: 14))
                    .foregroundStyle(YTM.text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    .onSubmit(saveMediaBase)

                HStack(spacing: 10) {
                    Button(action: saveMediaBase) {
                        Text(L("settings.mediaSave"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(YTM.onAccent)
                            .padding(.horizontal, 16)
                            .frame(height: 32)
                            .background(YTM.violet, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    if mediaSaved {
                        Label(L("settings.mediaSaved"), systemImage: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(YTM.violetBright)
                    }

                    Spacer(minLength: 0)
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text(L("settings.media"))
        } footer: {
            Text(L("settings.mediaHint"))
                .font(.system(size: 11))
        }
    }

    private func saveMediaBase() {
        MediaConfig.setBase(mediaBase)
        mediaBase = MediaConfig.base
        mediaSaved = true
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            mediaSaved = false
        }
    }

    private var appearanceSection: some View {
        Section {
            Toggle(isOn: $showLyrics) {
                Label(L("settings.showLyrics"), systemImage: "text.alignleft")
            }
            HStack {
                Label(L("settings.themeColor"), systemImage: "paintpalette")
                Spacer()
                Circle().fill(YTM.violet).frame(width: 20, height: 20)
                Text(L("settings.themeViolet"))
                    .font(.system(size: 13))
                    .foregroundStyle(YTM.textDim)
            }
        } header: {
            Text(L("settings.appearance"))
        }
        .tint(YTM.violet)
    }

    private var languageSection: some View {
        Section {
            Picker(selection: Binding(
                get: { localizer.selection },
                set: { localizer.selection = $0 }
            )) {
                ForEach(XYLanguage.allCases) { lang in
                    Text(lang.nativeName).tag(lang)
                }
            } label: {
                Label(L("settings.language"), systemImage: "globe")
            }
            .pickerStyle(.navigationLink)
        } header: {
            Text(L("settings.language"))
        } footer: {
            Text(localizer.selection == .system
                 ? "\(XYLanguage.resolved(.system).nativeName)"
                 : localizer.language.nativeName)
                .font(.system(size: 11))
        }
    }

    private var storageSection: some View {
        Section {
            HStack {
                Label(L("settings.cacheSize"), systemImage: "internaldrive")
                Spacer()
                Text(cacheSize).foregroundStyle(YTM.textDim)
            }
            Button(role: .destructive) {
                Self.clearCache()
                cacheSize = Self.formattedCacheSize()
            } label: {
                Label(L("settings.clearCache"), systemImage: "trash")
            }
            Button(role: .destructive) {
                confirmClearHistory = true
            } label: {
                Label(L("settings.clearHistory"), systemImage: "clock.arrow.circlepath")
            }
        } header: {
            Text(L("settings.storage"))
        }
    }

    private var membershipSection: some View {
        Section {
            Button {
                showMembership = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(YTM.violetBright)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L("settings.membership"))
                            .font(.system(size: 15))
                            .foregroundStyle(YTM.text)
                        Text(L(member.effectiveTier.titleKey))
                            .font(.system(size: 12))
                            .foregroundStyle(YTM.textDim)
                    }
                    Spacer(minLength: 0)
                    if member.isActive {
                        Text(L("member.active"))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(YTM.violetBright)
                    } else {
                        Text(L("member.upgrade"))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(YTM.onAccent)
                            .padding(.horizontal, 12)
                            .frame(height: 26)
                            .background(YTM.violet, in: Capsule())
                    }
                }
            }
        } header: {
            Text(L("settings.membership"))
        }
    }

    private var accountSection: some View {
        Section {
            if let user = api.user {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(YTM.surfaceHigh)
                        Text(String(user.username.prefix(1)).uppercased())
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(YTM.text)
                    }
                    .frame(width: 40, height: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(user.username).font(.system(size: 15, weight: .semibold))
                        if let email = user.email {
                            Text(email).font(.system(size: 12)).foregroundStyle(YTM.textDim)
                        }
                    }
                }
                HStack {
                    Label(L("account.favorites"), systemImage: "star")
                    Spacer()
                    Text("\(api.counts.favorites)").foregroundStyle(YTM.textDim)
                }
                HStack {
                    Label(L("account.history"), systemImage: "clock")
                    Spacer()
                    Text("\(api.counts.history)").foregroundStyle(YTM.textDim)
                }
                Button(role: .destructive) {
                    confirmLogout = true
                } label: {
                    Label(L("account.logout"), systemImage: "rectangle.portrait.and.arrow.right")
                }
            } else {
                Button {
                    showAuth = true
                } label: {
                    Label(L("account.login"), systemImage: "person.crop.circle")
                }
            }
        } header: {
            Text(L("settings.account"))
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Label(L("settings.version"), systemImage: "info.circle")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(YTM.textDim)
            }
            Link(destination: URL(string: "https://github.com/Leechuihui")!) {
                HStack {
                    Label(L("settings.author"), systemImage: "person")
                    Spacer()
                    Text("Leechuihui").foregroundStyle(YTM.violetBright)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(YTM.textFaint)
                }
            }
            Link(destination: URL(string: "https://github.com/Leechuihui/xuanyin")!) {
                HStack {
                    Label(L("settings.website"), systemImage: "globe")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(YTM.textFaint)
                }
            }
            HStack {
                Label(L("settings.copyright"), systemImage: "c.circle")
                Spacer()
                Text("玄音台").foregroundStyle(YTM.textDim)
            }
        } header: {
            Text(L("settings.about"))
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                Text(L("settings.tagline"))
                Text(L("settings.authorLine"))
            }
            .font(.system(size: 11))
        }
    }

    // MARK: - Cache helpers

    private static func cacheDirectory() -> URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
    }

    private static func formattedCacheSize() -> String {
        guard let dir = cacheDirectory() else { return "0 MB" }
        let keys: [URLResourceKey] = [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey]
        guard let files = FileManager.default.enumerator(at: dir, includingPropertiesForKeys: keys) else { return "0 MB" }
        var total = 0
        for case let url as URL in files {
            let values = try? url.resourceValues(forKeys: Set(keys))
            total += values?.totalFileAllocatedSize ?? values?.fileAllocatedSize ?? 0
        }
        return ByteCountFormatter.string(fromByteCount: Int64(total), countStyle: .file)
    }

    private static func clearCache() {
        guard let dir = cacheDirectory() else { return }
        let items = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
        for item in items { try? FileManager.default.removeItem(at: item) }
        URLCache.shared.removeAllCachedResponses()
    }
}
