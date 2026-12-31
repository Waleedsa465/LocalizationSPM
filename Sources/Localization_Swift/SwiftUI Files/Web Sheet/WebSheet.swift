#if os(iOS)
import SwiftUI
import WebKit

/// A title and link to show in a `WebSheet`.
public struct WebSheetPage: Identifiable, Hashable, Sendable {
    public let title: String
    public let link: String

    public var id: String { link }

    public init(title: String, link: String) {
        self.title = title
        self.link = link
    }
}

// MARK: - A web page with loading and retry
/// Usually shown with `.webSheet(...)`. To push it yourself, e.g. from a
/// `NavigationLink`, pass `presentation: .push`.
public struct WebSheet: View {

    private let presentation: WebSheetPresentation
    private let style: WebSheetStyle
    private let buttons: [WebSheetButton]
    private let hidesSystemBackButton: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var controller: WebSheetController

    public init(
        page: WebSheetPage,
        presentation: WebSheetPresentation = .sheet,
        style: WebSheetStyle = .standard,
        buttons: [WebSheetButton] = []
    ) {
        var closeButton = style.closeButton
        switch presentation {
        case .sheet:
            break
        case .fullScreen:
            if buttons.isEmpty { closeButton = closeButton ?? .dismissChevron }
        case .push:
            if style.allowsSwipeToDismiss { closeButton = nil }
        }
        self.presentation = presentation
        self.style = style
        self.buttons = [closeButton].compactMap { $0 } + buttons
        self.hidesSystemBackButton = closeButton != nil
        _controller = StateObject(wrappedValue: WebSheetController(page: page))
    }

    public init(
        title: String,
        link: String,
        presentation: WebSheetPresentation = .sheet,
        style: WebSheetStyle = .standard,
        buttons: [WebSheetButton] = []
    ) {
        self.init(page: WebSheetPage(title: title, link: link),
                  presentation: presentation, style: style, buttons: buttons)
    }

    public var body: some View {
        switch presentation {
        case .sheet:
            sheet
                .interactiveDismissDisabled(!style.allowsSwipeToDismiss && !buttons.isEmpty)
        case .fullScreen:
            navigation
        case .push:
            content.navigationBarBackButtonHidden(hidesSystemBackButton)
        }
    }

    @ViewBuilder
    private var sheet: some View {
        if #available(iOS 16.0, *) {
            navigation
                .presentationDetents([.large])
                .presentationDragIndicator(style.showsGrabber ? .visible : .hidden)
        } else {
            navigation
        }
    }

    @ViewBuilder
    private var navigation: some View {
        if #available(iOS 16.0, *) {
            NavigationStack { content }
        } else {
            NavigationView { content }.navigationViewStyle(.stack)
        }
    }

    @ViewBuilder
    private var content: some View {
        if #available(iOS 16.0, *) {
            page.toolbarColorScheme(barColorScheme, for: .navigationBar)
        } else {
            page
        }
    }

    @ViewBuilder
    private var page: some View {
        let page = WebSheetWebView(controller: controller, bottomInset: hasFloatingBar ? floatingBarHeight : 0)
            .id(controller.attempt)
            .opacity(controller.state == .failed ? 0 : 1)
            .ignoresSafeArea(edges: pageEdges)
            .overlay { status }
            .navigationTitle(controller.page.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) { bar(.topLeading) }
                ToolbarItemGroup(placement: .navigationBarTrailing) { bar(.topTrailing) }
            }
        if buttons(at: .bottom).isEmpty {
            page
        } else if hasFloatingBar {
            page.overlay(alignment: .bottom) { floatingBar }
        } else {
            page.toolbar {
                ToolbarItemGroup(placement: .bottomBar) { bottomBar }
            }
        }
    }

    private var isBehindBars: Bool {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) { return style.extendsBehindBars }
        #endif
        return false
    }

    private var barColorScheme: ColorScheme? { isBehindBars ? controller.pageColorScheme : nil }

    private var pageEdges: Edge.Set {
        if isBehindBars { return .all }
        return buttons(at: .bottom).isEmpty ? .bottom : []
    }

    private func buttons(at placement: WebSheetButton.Placement) -> [WebSheetButton] {
        buttons.filter { $0.placement == placement }
    }

    private func bar(_ placement: WebSheetButton.Placement) -> some View {
        let items = buttons(at: placement)
        return ForEach(items.indices, id: \.self) { barButton(items[$0]) }
    }

    private var bottomBar: some View {
        let items = buttons(at: .bottom)
        return ForEach(items.indices, id: \.self) { index in
            if index > 0 { Spacer() }
            barButton(items[index])
        }
    }

    private let floatingBarHeight: CGFloat = 60

    private var hasFloatingBar: Bool { isBehindBars && !buttons(at: .bottom).isEmpty }

    @ViewBuilder
    private var floatingBar: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            let items = buttons(at: .bottom)
            GlassEffectContainer {
                HStack(spacing: 0) {
                    ForEach(items.indices, id: \.self) { index in
                        if index > 0 { Spacer(minLength: 8) }
                        barButton(items[index])
                            .font(.body.weight(.medium))
                            .buttonStyle(FloatingButtonStyle(isIcon: items[index].systemImage != nil))
                    }
                }
            }
            .padding(.horizontal, 24)
            .frame(height: floatingBarHeight)
            .environment(\.colorScheme, controller.pageColorScheme ?? colorScheme)
        }
        #endif
    }

    private func barButton(_ item: WebSheetButton) -> some View {
        Button {
            controller.dismissAction = { dismiss() }
            item.action(controller)
        } label: {
            if let systemImage = item.systemImage {
                Image(systemName: systemImage).accessibilityLabel(item.title)
            } else {
                Text(item.title)
            }
        }
        .tint(style.tint)
        .disabled(!item.isEnabled(controller))
    }

    @ViewBuilder
    private var status: some View {
        switch controller.state {
        case .loading:
            ProgressView().tint(style.tint)
        case .failed:
            VStack(spacing: 8) {
                Text(style.errorMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Button {
                    controller.reload()
                } label: {
                    Text(style.retryTitle)
                        .font(.headline)
                        .foregroundColor(style.tint)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
        case .loaded:
            EmptyView()
        }
    }
}

#if compiler(>=6.2)
@available(iOS 26.0, *)
private struct FloatingButtonStyle: ButtonStyle {
    let isIcon: Bool
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .lineLimit(1)
            .foregroundStyle(isEnabled ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
            .padding(.horizontal, isIcon ? 0 : 18)
            .frame(minWidth: 48, minHeight: 48)
            .contentShape(Capsule())
            .glassEffect(.regular.interactive(), in: Capsule())
    }
}
#endif

private struct WebSheetWebView: UIViewRepresentable {

    let controller: WebSheetController
    let bottomInset: CGFloat

    func makeCoordinator() -> Coordinator { Coordinator(controller: controller) }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .clear
        controller.attach(webView)
        if let url = URL(string: controller.page.link) {
            webView.load(URLRequest(url: url))
        } else {
            Task { @MainActor in controller.state = .failed }
        }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.scrollView.contentInset.bottom != bottomInset {
            webView.scrollView.contentInset.bottom = bottomInset
            webView.scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let controller: WebSheetController

        init(controller: WebSheetController) { self.controller = controller }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            webView.isOpaque = true
            webView.backgroundColor = nil
            controller.state = .loaded
            controller.updatePageColorScheme()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            controller.updatePageColorScheme()
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            guard (error as? URLError)?.code != .cancelled else { return }
            guard controller.state != .loaded else { return }
            controller.state = .failed
        }
    }
}
#endif
