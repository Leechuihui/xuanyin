import SwiftUI
import WebKit

/// Plays a track through YouTube's official embedded player.
///
/// The catalogue is a YouTube index, so tracks without a hosted file are
/// played the same way the website plays them: with the public embed player.
/// This is YouTube's supported embedding mechanism, not a workaround.
struct YouTubeEmbedView: UIViewRepresentable {
    let sourceId: String
    var autoplay: Bool = true

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsPictureInPictureMediaPlayback = true

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.isScrollEnabled = false
        web.scrollView.backgroundColor = .black
        web.navigationDelegate = context.coordinator
        load(web)
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        guard context.coordinator.loadedId != sourceId else { return }
        context.coordinator.loadedId = sourceId
        load(web)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var loadedId: String?
    }

    /// Loads the embed URL directly so the page has a real https origin.
    /// Loading it from an HTML string leaves the origin as `about:blank`,
    /// which YouTube refuses to play.
    private func load(_ web: WKWebView) {
        var components = URLComponents(string: "https://www.youtube.com/embed/\(sourceId)")
        components?.queryItems = [
            URLQueryItem(name: "autoplay", value: autoplay ? "1" : "0"),
            URLQueryItem(name: "playsinline", value: "1"),
            URLQueryItem(name: "rel", value: "0"),
            URLQueryItem(name: "modestbranding", value: "1"),
        ]
        guard let url = components?.url else { return }
        web.load(URLRequest(url: url))
    }
}
