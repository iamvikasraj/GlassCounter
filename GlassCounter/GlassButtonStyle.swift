import SwiftUI

struct GlassButtonStyle: ButtonStyle {
    private static let duration = 0.32
    static let spring = Animation.bouncy(duration: duration, extraBounce: 0.02)
    /// The same pace without the bounce, for changes that repeat.
    static let steady = Animation.smooth(duration: duration)
    /// The one colour for the label and the countdown.
    static let ink = Color(red: 0.13, green: 0.17, blue: 0.22)

    var countdown: (deadline: ContinuousClock.Instant, duration: Duration)? = nil
    var stoppedProgress: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let topHighlight = LinearGradient(
        stops: [
            .init(color: .white.opacity(0.9), location: 0),
            .init(color: .white.opacity(0.1), location: 0.4)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    private static let bottomHighlight = LinearGradient(
        stops: [
            .init(color: .white.opacity(0.7), location: 0),
            .init(color: .white.opacity(0), location: 0.3)
        ],
        startPoint: .bottom,
        endPoint: .top
    )

    private static let leadingShadow = LinearGradient(
        stops: [
            .init(color: .black.opacity(0.08), location: 0),
            .init(color: .black.opacity(0), location: 0.3)
        ],
        startPoint: .leading,
        endPoint: .topTrailing
    )

    private static let trailingShadow = LinearGradient(
        stops: [
            .init(color: .black.opacity(0.12), location: 0),
            .init(color: .black.opacity(0), location: 0.25)
        ],
        startPoint: .trailing,
        endPoint: .topLeading
    )

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 200)
        let strokeWidth: CGFloat = 2
        let isPressed = configuration.isPressed

        configuration.label
            .padding(20)
            .background {
                ZStack {
                    CountdownFill(countdown: countdown, stoppedProgress: stoppedProgress)
                        .opacity(countdown == nil ? 0 : 1)
                    shape.stroke(Self.leadingShadow, lineWidth: strokeWidth)
                        .blendMode(.darken)
                    shape.stroke(Self.trailingShadow, lineWidth: strokeWidth)
                        .blendMode(.darken)
                    shape.stroke(Self.bottomHighlight, lineWidth: strokeWidth)
                        .blendMode(.overlay)
                    shape.stroke(Self.topHighlight, lineWidth: strokeWidth)
                }
            }
            .clipShape(shape)
            .contentShape(shape)
            .shadow(
                color: .black.opacity(isPressed ? 0.1 : 0.25),
                radius: isPressed ? 4 : 8,
                y: isPressed ? 8 : 12
            )
            .scaleEffect(isPressed ? 0.88 : 1)
            .animation(reduceMotion ? nil : Self.spring, value: isPressed)
    }
}

/// A soft tint that crosses the button from left to right, and is full when the time is up.
///
/// The button clips it. Undo stops it where it is while it fades.
private struct CountdownFill: View {
    let countdown: (deadline: ContinuousClock.Instant, duration: Duration)?
    /// The share of time that was left when the countdown stopped.
    let stoppedProgress: Double

    var body: some View {
        TimelineView(.animation(paused: countdown == nil)) { _ in
            let remaining = countdown.map {
                max(.zero, ContinuousClock.now.duration(to: $0.deadline)) / $0.duration
            } ?? stoppedProgress

            LeadingPart(fraction: 1 - remaining)
                .fill(GlassButtonStyle.ink.opacity(0.05))
        }
    }

    /// `fraction` is deliberately not animatable. The clock sets it on every frame, while the
    /// size is free to spring along with the button.
    private struct LeadingPart: Shape {
        let fraction: Double

        func path(in rect: CGRect) -> Path {
            Path(CGRect(x: rect.minX, y: rect.minY, width: rect.width * fraction, height: rect.height))
        }
    }
}
