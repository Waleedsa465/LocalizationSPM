#if os(iOS)
import SwiftUI

/// How a `WebSheet` looks and closes, in any presentation. Every option has a default.
public struct WebSheetStyle: Sendable {
    /// Color of the buttons and the spinner.
    public var tint: Color
    /// The button that closes the sheet. `nil` removes it.
    public var closeButton: WebSheetButton?
    /// The small handle at the top (iOS 16+, sheets only).
    public var showsGrabber: Bool
    /// Whether a swipe closes it: down for a sheet, back for a pushed page. A pushed page then uses
    /// the system back button instead of `closeButton`. A sheet with no buttons can always be swiped away.
    public var allowsSwipeToDismiss: Bool
    /// Whether the page fills the screen behind the glass bars (iOS 26+). Otherwise it stays between them.
    public var extendsBehindBars: Bool
    public var errorMessage: String
    public var retryTitle: String

    public init(
        tint: Color = .accentColor,
        closeButton: WebSheetButton? = .dismissChevron,
        showsGrabber: Bool = false,
        allowsSwipeToDismiss: Bool = false,
        extendsBehindBars: Bool = true,
        errorMessage: String = Localized("This page could not be loaded."),
        retryTitle: String = Localized("Try Again")
    ) {
        self.tint = tint
        self.closeButton = closeButton
        self.showsGrabber = showsGrabber
        self.allowsSwipeToDismiss = allowsSwipeToDismiss
        self.extendsBehindBars = extendsBehindBars
        self.errorMessage = errorMessage
        self.retryTitle = retryTitle
    }

    /// Back arrow on the left, no grabber, no swipe down.
    public static var standard: WebSheetStyle { WebSheetStyle() }

    /// "Done" on the right, with a grabber and swipe down.
    public static var classic: WebSheetStyle { classic() }

    public static func classic(tint: Color = .accentColor) -> WebSheetStyle {
        WebSheetStyle(tint: tint, closeButton: .done, showsGrabber: true, allowsSwipeToDismiss: true)
    }
}

/// A button in the top or bottom bar of a `WebSheet`.
public struct WebSheetButton: Sendable {
    public enum Placement: Sendable { case topLeading, topTrailing, bottom }

    public var title: String
    /// SF Symbol name. When set, the symbol is shown and `title` is read by VoiceOver.
    public var systemImage: String?
    public var placement: Placement
    var isEnabled: @MainActor @Sendable (WebSheetController) -> Bool
    var action: @MainActor @Sendable (WebSheetController) -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        placement: Placement = .topTrailing,
        isEnabled: @escaping @MainActor @Sendable (WebSheetController) -> Bool = { _ in true },
        action: @escaping @MainActor @Sendable (WebSheetController) -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.placement = placement
        self.isEnabled = isEnabled
        self.action = action
    }
}

// MARK: - Ready-made buttons
public extension WebSheetButton {

    /// Back arrow on the left that closes the sheet.
    static var dismissChevron: WebSheetButton {
        WebSheetButton(Localized("Close"), systemImage: "chevron.left", placement: .topLeading) { $0.dismiss() }
    }

    /// X on the left that closes the sheet.
    static var dismissX: WebSheetButton {
        WebSheetButton(Localized("Close"), systemImage: "xmark", placement: .topLeading) { $0.dismiss() }
    }

    /// "Done" on the right that closes the sheet.
    static var done: WebSheetButton {
        WebSheetButton(Localized("Done"), placement: .topTrailing) { $0.dismiss() }
    }

    /// Previous web page.
    static var goBack: WebSheetButton {
        WebSheetButton(Localized("Back"), systemImage: "arrow.left", placement: .bottom,
                       isEnabled: { $0.canGoBack }) { $0.goBack() }
    }

    /// Next web page.
    static var goForward: WebSheetButton {
        WebSheetButton(Localized("Forward"), systemImage: "arrow.right", placement: .bottom,
                       isEnabled: { $0.canGoForward }) { $0.goForward() }
    }

    static var reload: WebSheetButton {
        WebSheetButton(Localized("Reload"), systemImage: "arrow.clockwise", placement: .bottom) { $0.reload() }
    }

    static var openInBrowser: WebSheetButton {
        WebSheetButton(Localized("Open in Browser"), systemImage: "safari", placement: .bottom) { $0.openInBrowser() }
    }

    /// The same button in another place, e.g. `.reload.placed(.topTrailing)`.
    func placed(_ placement: Placement) -> WebSheetButton {
        var button = self
        button.placement = placement
        return button
    }
}
#endif
