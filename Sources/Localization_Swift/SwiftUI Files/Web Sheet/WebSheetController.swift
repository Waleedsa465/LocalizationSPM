#if os(iOS)
import SwiftUI
import WebKit

/// Passed to every `WebSheetButton` handler, to control the open sheet.
@MainActor
public final class WebSheetController: ObservableObject {

    public enum LoadState: Sendable { case loading, loaded, failed }

    public let page: WebSheetPage
    @Published public internal(set) var state: LoadState = .loading
    @Published public private(set) var canGoBack = false
    @Published public private(set) var canGoForward = false

    @Published private(set) var pageColorScheme: ColorScheme?

    @Published private(set) var attempt = 0
    var dismissAction: () -> Void = {}
    private(set) weak var webView: WKWebView?
    private var observations: [NSKeyValueObservation] = []

    init(page: WebSheetPage) { self.page = page }

    /// The page being shown, which changes when the user follows links.
    public var currentURL: URL? { webView?.url ?? URL(string: page.link) }

    public func dismiss() { dismissAction() }
    public func goBack() { webView?.goBack() }
    public func goForward() { webView?.goForward() }

    /// Reloads the page, or tries again if it never loaded.
    public func reload() {
        if state == .loaded {
            webView?.reload()
        } else {
            state = .loading
            pageColorScheme = nil
            attempt += 1
        }
    }

    public func openInBrowser() {
        guard let currentURL else { return }
        UIApplication.shared.open(currentURL)
    }

    func updatePageColorScheme() {
        guard state == .loaded, let webView, let background = webView.underPageBackgroundColor else { return }
        var white: CGFloat = 0
        var alpha: CGFloat = 0
        guard background.resolvedColor(with: webView.traitCollection).getWhite(&white, alpha: &alpha), alpha > 0 else { return }
        let scheme: ColorScheme = white > 0.5 ? .light : .dark
        if scheme != pageColorScheme { pageColorScheme = scheme }
    }

    func attach(_ webView: WKWebView) {
        self.webView = webView
        observations = [
            webView.observe(\.canGoBack) { [weak self] webView, _ in
                MainActor.assumeIsolated { self?.canGoBack = webView.canGoBack }
            },
            webView.observe(\.canGoForward) { [weak self] webView, _ in
                MainActor.assumeIsolated { self?.canGoForward = webView.canGoForward }
            },
            webView.observe(\.underPageBackgroundColor) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.updatePageColorScheme() }
            }
        ]
    }
}
#endif
