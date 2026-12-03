import SwiftUI

public struct BreathingEffect: ViewModifier {
    let scale: CGFloat
    let duration: Double
    @State private var expanded = false

    public func body(content: Content) -> some View {
        content
            .scaleEffect(expanded ? scale : 1)
            .task {
                try? await Task.sleep(nanoseconds: 900_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) { expanded = true }
            }
    }
}
