import Foundation

// MARK: - Content model (mirrors the site's window.DATA)

struct XYContent: Codable {
    var site: Site
    var categories: [Category]
    var channels: [Channel]
    var videos: [Video]
    var playlists: [Playlist]
}

struct Site: Codable {
    var name: String
    var latin: String
    var tagline: String
}

struct Category: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var glyph: String
    var desc: String
}

struct Channel: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var handle: String
    var category: String
    var glyph: String
    var subscribers: Int
    var videoCount: Int
    var joined: String
    var description: String
}

struct Video: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var channelId: String
    var category: String
    var duration: Int
    var views: Int
    var publishedAt: String
    var tags: [String]
    var description: String
    var file: String?
    var sourceId: String?
    var thumb: String?
    var uploader: String
}

struct Playlist: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var desc: String
    var category: String
    var channelId: String
    var videoIds: [String]
}

// MARK: - Helpers

extension Video {
    /// Stream URL built from the media server configured in Settings.
    /// Returns nil until the user supplies a base URL.
    var streamURL: URL? {
        guard file != nil else { return nil }
        let base = MediaConfig.base
        guard !base.isEmpty else { return nil }
        var c = URLComponents(string: "\(base)/media/r2/\(id).mp4")
        c?.queryItems = [URLQueryItem(name: "v", value: "2")]
        return c?.url
    }

    /// Public YouTube page for this track.
    var youtubeURL: URL? {
        guard let sourceId else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(sourceId)")
    }

    /// Absolute thumbnail URL. Relative paths are resolved against the media
    /// server when one is configured; otherwise YouTube's public CDN is used.
    var thumbURL: URL? {
        if let thumb, !thumb.isEmpty {
            if thumb.hasPrefix("http") { return URL(string: thumb) }
            let base = MediaConfig.base
            if !base.isEmpty { return URL(string: base + "/" + thumb) }
        }
        if let sourceId { return URL(string: "https://i.ytimg.com/vi/\(sourceId)/hqdefault.jpg") }
        return nil
    }

    var durationText: String {
        let h = duration / 3600, m = (duration % 3600) / 60, s = duration % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }

    var viewsText: String {
        if views >= 10_000 { return String(format: "%.1f万次观看", Double(views) / 10_000) }
        if views >= 1_000 { return String(format: "%.1f千次观看", Double(views) / 1_000) }
        return "\(views)次观看"
    }
}

// MARK: - Store

@MainActor
final class ContentStore: ObservableObject {
    static let shared = ContentStore()

    @Published private(set) var content: XYContent?

    private init() { load() }

    private func load() {
        guard let url = Bundle.main.url(forResource: "content", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            assertionFailure("content.json missing from bundle")
            return
        }
        content = try? JSONDecoder().decode(XYContent.self, from: data)
    }

    var videos: [Video] { content?.videos ?? [] }
    var channels: [Channel] { content?.channels ?? [] }
    var categories: [Category] { content?.categories ?? [] }
    var playlists: [Playlist] { content?.playlists ?? [] }

    func video(_ id: String) -> Video? { videos.first { $0.id == id } }
    func channel(_ id: String) -> Channel? { channels.first { $0.id == id } }
    func videos(in category: String) -> [Video] { videos.filter { $0.category == category } }
    func videos(byChannel id: String) -> [Video] { videos.filter { $0.channelId == id } }
    func playlistVideos(_ p: Playlist) -> [Video] { p.videoIds.compactMap { video($0) } }

    /// Home feed rows, YouTube Music style.
    /// Tracks that can actually be streamed right now.
    var playable: [Video] { videos.filter { $0.streamURL != nil } }

    /// Categories pinned to the bottom of the home feed, in this order.
    /// Traditional-culture shelves sit below the mainstream music shelves.
    static let trailingCategories = ["taoism", "buddhism"]

    /// Orders a shelf so tracks with hosted audio come first, then the rest.
    /// Everything stays reachable; unplayable entries offer a YouTube link.
    private func shelfOrder(_ list: [Video]) -> [Video] {
        list.sorted { a, b in
            let ap = a.streamURL != nil, bp = b.streamURL != nil
            if ap != bp { return ap }
            return a.views > b.views
        }
    }

    var homeRows: [(String, [Video])] {
        var rows: [(String, [Video])] = []
        // Prefer playable tracks at the top of each shelf, but keep the whole
        // catalogue browsable so the library keeps growing.
        let pool = videos
        let featured = shelfOrder(pool.filter { $0.views > 200_000 })
        if !featured.isEmpty { rows.append(("为你推荐", Array(featured.prefix(12)))) }
        rows.append(("快速选择", Array(shelfOrder(pool).prefix(12))))

        // Music first, then any other category, with 道教 / 佛教 last.
        let ordered = categories.sorted { a, b in
            let ai = Self.trailingCategories.firstIndex(of: a.id) ?? -1
            let bi = Self.trailingCategories.firstIndex(of: b.id) ?? -1
            if ai >= 0 || bi >= 0 {
                // Anything pinned sorts after everything unpinned.
                if ai < 0 { return true }
                if bi < 0 { return false }
                return ai < bi
            }
            return false
        }

        for cat in ordered {
            let list = shelfOrder(pool.filter { $0.category == cat.id })
            if !list.isEmpty { rows.append((cat.name, Array(list.prefix(12)))) }
        }
        return rows
    }
}
