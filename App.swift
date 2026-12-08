import SwiftUI
import WebKit
import SafariServices

@main
struct EarnTokApp: App {
    var body: some Scene {
        WindowGroup { Web().background(Color.black).preferredColorScheme(.dark) }
    }
}

struct Web: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.isOpaque = false
        web.backgroundColor = .black
        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    // TikTok opens in the system Safari view, so the app never sees the password
    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url, url.scheme == "https" else {
                decisionHandler(.allow)
                return
            }
            decisionHandler(.cancel)
            webView.window?.rootViewController?.present(SFSafariViewController(url: url), animated: true)
        }
    }
}
