#if os(iOS)
import SwiftUI

/// How `.webSheet(...)` opens the page.
public enum WebSheetPresentation: Sendable {
    /// A sheet from the bottom.
    case sheet
    /// Covers the whole screen.
    case fullScreen
    /// Pushed onto the `NavigationStack` around the view (`NavigationView` on iOS 15).
    case push
}

public extension View {

    /// Opens a web page while `isPresented` is true.
    func webSheet(
        isPresented: Binding<Bool>,
        title: String,
        link: String,
        presentation: WebSheetPresentation = .sheet,
        style: WebSheetStyle = .standard,
        buttons: [WebSheetButton] = [],
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        let page = WebSheetPage(title: title, link: link)
        return webSheet(
            page: Binding(
                get: { isPresented.wrappedValue ? page : nil },
                set: { isPresented.wrappedValue = $0 != nil }
            ),
            presentation: presentation,
            style: style,
            buttons: buttons,
            onDismiss: onDismiss
        )
    }

    /// Opens a web page while `page` is set. Use one for several pages.
    func webSheet(
        page: Binding<WebSheetPage?>,
        presentation: WebSheetPresentation = .sheet,
        style: WebSheetStyle = .standard,
        buttons: [WebSheetButton] = [],
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        modifier(WebSheetPresenter(
            page: page, presentation: presentation, style: style, buttons: buttons, onDismiss: onDismiss
        ))
    }
}

private struct WebSheetPresenter: ViewModifier {

    @Binding var page: WebSheetPage?
    let presentation: WebSheetPresentation
    let style: WebSheetStyle
    let buttons: [WebSheetButton]
    let onDismiss: (() -> Void)?

    @State private var lastPage: WebSheetPage?

    func body(content: Content) -> some View {
        switch presentation {
        case .sheet:
            content.sheet(item: $page, onDismiss: onDismiss) { webSheet($0) }
        case .fullScreen:
            content.fullScreenCover(item: $page, onDismiss: onDismiss) { webSheet($0) }
        case .push:
            pushing(content)
                .onChange(of: page) { newPage in
                    if let newPage { lastPage = newPage } else { onDismiss?() }
                }
        }
    }

    @ViewBuilder
    private func pushing(_ content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.navigationDestination(isPresented: isPushed) { pushedPage }
        } else {
            content.background(
                NavigationLink(isActive: isPushed) { pushedPage } label: { EmptyView() }.hidden()
            )
        }
    }

    private var isPushed: Binding<Bool> {
        Binding(get: { page != nil }, set: { if !$0 { page = nil } })
    }

    @ViewBuilder
    private var pushedPage: some View {
        if let page = page ?? lastPage { webSheet(page) }
    }

    private func webSheet(_ page: WebSheetPage) -> WebSheet {
        WebSheet(page: page, presentation: presentation, style: style, buttons: buttons)
    }
}
#endif
