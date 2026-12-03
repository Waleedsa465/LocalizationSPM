import SwiftUI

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
    
    /// True only when glass is requested and the OS supports it.
    private var usesGlass: Bool {
#if compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *) { return isGlass }
#endif
        return false
    }
    
    /// Glass follows the system label color; the white card always uses black.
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
    
    /// Space kept between the toast and each side.
    private var insets: EdgeInsets {
        EdgeInsets(top: topPadding, leading: leadingPadding, bottom: bottomPadding, trailing: trailingPadding)
    }
    
    /// Slides in from the aligned edge; scales in when vertically centered.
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
            .task(id: TimerID(isPresented: isPresented, title: title, subtitle: subtitle)) {
                guard isPresented, duration > 0 else { return }
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                guard !Task.isCancelled else { return }
                isPresented = false
            }
            .onChange(of: isPresented) { presented in
                if !presented { onDismiss?() }
            }
    }
    
    /// With an image: image on the left, text beside it, both vertically centered.
    /// Without one: only the text. The height always follows the content plus 10 above and below.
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

/// Clear Liquid Glass on iOS 26 / macOS 26 and newer when `isGlass` is true, otherwise a solid card
/// with a drop shadow.
private struct ToastBackground: ViewModifier {
    let isGlass: Bool
    let color: Color
    let cornerRadius: CGFloat

    /// Short toasts get fully rounded ends; taller ones become a rounded rectangle.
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
