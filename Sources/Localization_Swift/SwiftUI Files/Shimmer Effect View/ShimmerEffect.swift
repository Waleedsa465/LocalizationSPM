import SwiftUI

public struct ShimmerEffect: ViewModifier {
    let cornerRadius: CGFloat
    let duration: Double
    let pause: Double
    @State private var phase: CGFloat = 0

    public func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                LinearGradient(colors: [.clear, Color.white.opacity(0.4), .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: w * 0.4, height: h * 3)
                    .rotationEffect(.degrees(20))
                    .position(x: -w * 0.3 + phase * w * 1.6, y: h / 2)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .allowsHitTesting(false)
        }
        .task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            while !Task.isCancelled {
                phase = 0
                withAnimation(.easeInOut(duration: duration)) { phase = 1 }
                try? await Task.sleep(nanoseconds: UInt64((duration + pause) * 1_000_000_000))
            }
        }
    }
}
