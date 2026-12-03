import SwiftUI
#if os(macOS)
import AppKit
#endif

public struct ToastModifier: ViewModifier {
    @Binding var isPresented: Bool
    let icon: Image?
    let title: String
    let subtitle: String?
    let iconColor: Color?
    let imageWidth: CGFloat
    let imageHeight: CGFloat
    let imageContentMode: ContentMode
    let textColor: Color?
    let subtitleColor: Color?
    let backgroundColor: Color
    let maxWidth: CGFloat
    let cornerRadius: CGFloat
    let duration: Double
    let isGlass: Bool
    let alignment: Alignment
    let topPadding: CGFloat
    let bottomPadding: CGFloat
    let leadingPadding: CGFloat
    let trailingPadding: CGFloat
    let onDismiss: (() -> Void)?
    
#if os(macOS)
    @StateObject var macPresenter = MacToastPresenter()
#endif
    
    private var usesGlass: Bool {
#if compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *) { return isGlass }
#endif
        return false
    }
    
    private var titleStyle: Color {
        textColor ?? (usesGlass ? .primary : .black)
    }
    
    private var subtitleStyle: Color {
        subtitleColor ?? (usesGlass ? .secondary : Color(white: 0.4))
    }
    
    private struct TimerID: Equatable {
        let isPresented: Bool
        let title: String
        let subtitle: String?
    }
    
    private var insets: EdgeInsets {
        EdgeInsets(top: topPadding, leading: leadingPadding, bottom: bottomPadding, trailing: trailingPadding)
    }
    
    private var transition: AnyTransition {
        if alignment.vertical == .top {
            return .move(edge: .top).combined(with: .opacity)
        }
        if alignment.vertical == .bottom {
            return .move(edge: .bottom).combined(with: .opacity)
        }
        return .scale(scale: 0.8).combined(with: .opacity)
    }
    
    public func body(content: Content) -> some View {
        presentation(content)
            .task(id: TimerID(isPresented: isPresented, title: title, subtitle: subtitle)) {
#if os(macOS)
                if isPresented {
                    macPresenter.show(AnyView(toast), alignment: alignment, transition: transition)
                } else {
                    macPresenter.hide()
                }
#endif
                guard isPresented, duration > 0 else { return }
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                guard !Task.isCancelled else { return }
                isPresented = false
            }
            .onChange(of: isPresented) { presented in
                if !presented { onDismiss?() }
            }
    }
    
    private func presentation(_ content: Content) -> some View {
#if os(macOS)
        content
            .background(MacWindowReader { macPresenter.hostWindow = $0 })
            .onDisappear { macPresenter.close() }
#else
        content
            .overlay(
                ZStack {
                    if isPresented {
                        toast
                            .transition(transition)
                    }
                }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: isPresented)
            )
#endif
    }
    
    private var toast: some View {
        HStack(alignment: .center, spacing: 12) {
            if let icon {
                icon
                    .resizable()
                    .aspectRatio(contentMode: imageContentMode)
                    .frame(width: imageWidth, height: imageHeight)
                    .foregroundColor(iconColor ?? titleStyle)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 2)
                    .accessibilityHidden(true)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .foregroundColor(titleStyle)
                
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(subtitleStyle)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, 16)
        .padding(.trailing, icon == nil ? 16 : 24)
        .padding(.vertical, 10)
        .modifier(ToastBackground(isGlass: isGlass, color: backgroundColor, cornerRadius: cornerRadius))
        .accessibilityElement(children: .combine)
        .onTapGesture { isPresented = false }
        .frame(maxWidth: maxWidth, alignment: Alignment(horizontal: alignment.horizontal, vertical: .center))
        .padding(insets)
    }
}

private struct ToastBackground: ViewModifier {
    let isGlass: Bool
    let color: Color
    let cornerRadius: CGFloat

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
    }

    func body(content: Content) -> some View {
#if compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *), isGlass {
            content
                .contentShape(shape)
                .glassEffect(.clear, in: shape)
        } else {
            solid(content)
        }
#else
        solid(content)
#endif
    }

    private func solid(_ content: Content) -> some View {
        content
            .background(shape.fill(color).shadow(color: .black.opacity(0.2), radius: 16, x: 0, y: 8))
            .contentShape(shape)
    }
}

#if os(macOS)
@MainActor
final class MacToastPresenter: ObservableObject {
    @Published private(set) var isShown = false
    @Published private(set) var toast: AnyView?
    private(set) var alignment: Alignment = .center
    private(set) var transition: AnyTransition = .opacity
    private(set) var panel: NSPanel?
    private var closeTask: Task<Void, Never>?
    private var resizeObserver: NSObjectProtocol?

    weak var hostWindow: NSWindow? {
        didSet { attach() }
    }

    func show(_ toast: AnyView, alignment: Alignment, transition: AnyTransition) {
        closeTask?.cancel()
        self.alignment = alignment
        self.transition = transition
        self.toast = toast

        if panel == nil {
            attach()
        } else {
            isShown = true
        }
    }

    private func attach() {
        guard panel == nil, toast != nil, let window = hostWindow else { return }
        guard window.isVisible else {
            Task {
                try? await Task.sleep(nanoseconds: 100_000_000)
                attach()
            }
            return
        }

        let panel = NSPanel(
            contentRect: contentFrame(of: window),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.collectionBehavior = [.fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.appearance = window.effectiveAppearance

        let host = NSHostingView(rootView: MacToastScreen(presenter: self))
        if #available(macOS 13.0, *) {
            host.sizingOptions = []
        }
        panel.contentView = host
        panel.setFrame(contentFrame(of: window), display: true)
        window.addChildWindow(panel, ordered: .above)
        self.panel = panel

        resizeObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didResizeNotification,
            object: window,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.fitToWindow() }
        }

        DispatchQueue.main.async { self.isShown = true }
    }

    private func contentFrame(of window: NSWindow) -> NSRect {
        window.convertToScreen(window.contentLayoutRect)
    }

    private func fitToWindow() {
        guard let panel, let window = hostWindow else { return }
        panel.setFrame(contentFrame(of: window), display: true)
    }

    func hide() {
        isShown = false
        guard panel != nil else {
            toast = nil
            return
        }
        closeTask?.cancel()
        closeTask = Task {
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !Task.isCancelled else { return }
            close()
        }
    }

    func close() {
        closeTask?.cancel()
        isShown = false
        if let resizeObserver {
            NotificationCenter.default.removeObserver(resizeObserver)
        }
        resizeObserver = nil
        if let panel {
            panel.parent?.removeChildWindow(panel)
        }
        panel?.orderOut(nil)
        panel?.contentView = nil
        panel = nil
        toast = nil
    }
}

private struct MacWindowReader: NSViewRepresentable {
    let onChange: @MainActor (NSWindow?) -> Void

    final class ReaderView: NSView {
        var onChange: (@MainActor (NSWindow?) -> Void)?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            let window = window
            DispatchQueue.main.async { [onChange] in onChange?(window) }
        }
    }

    func makeNSView(context: Context) -> ReaderView {
        let view = ReaderView()
        view.onChange = onChange
        return view
    }

    func updateNSView(_ nsView: ReaderView, context: Context) {}
}

private struct MacToastScreen: View {
    @ObservedObject var presenter: MacToastPresenter

    var body: some View {
        ZStack {
            if presenter.isShown, let toast = presenter.toast {
                toast
                    .transition(presenter.transition)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: presenter.alignment)
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: presenter.isShown)
    }
}
#endif
