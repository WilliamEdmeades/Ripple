import SwiftUI

/// Applies Ripple's one signature motion treatment to a newly shown winning recommendation.
struct RippleSweepModifier<Trigger: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion

    let trigger: Trigger
    let isEnabled: Bool

    @State private var sweepProgress = -0.9
    @State private var sweepOpacity = 0.0

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { proxy in
                    if accessibilityReduceMotion == false && isEnabled {
                        LinearGradient(
                            colors: [
                                .clear,
                                Color.white.opacity(0.22),
                                .clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(width: proxy.size.width * 0.4)
                        .rotationEffect(.degrees(10))
                        .offset(x: proxy.size.width * sweepProgress)
                        .opacity(sweepOpacity)
                        .allowsHitTesting(false)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: RippleCornerRadius.large))
            }
            .onAppear {
                playSweep()
            }
            .onChange(of: trigger) { _, _ in
                playSweep()
            }
    }

    private func playSweep() {
        guard accessibilityReduceMotion == false, isEnabled else {
            sweepProgress = -0.9
            sweepOpacity = 0
            return
        }

        sweepProgress = -0.9
        sweepOpacity = 0

        withAnimation(.easeOut(duration: 0.12)) {
            sweepOpacity = 1
        }

        withAnimation(.easeInOut(duration: 0.7)) {
            sweepProgress = 1.3
        }

        withAnimation(.easeOut(duration: 0.2).delay(0.5)) {
            sweepOpacity = 0
        }
    }
}

extension View {
    /// Plays Ripple Sweep when the supplied trigger changes.
    func rippleSweep<Trigger: Equatable>(
        trigger: Trigger,
        isEnabled: Bool = true
    ) -> some View {
        modifier(RippleSweepModifier(trigger: trigger, isEnabled: isEnabled))
    }
}
