import SwiftUI

struct ArchiveButton: View {
    private enum Phase: Equatable {
        case archive(stoppedProgress: Double)
        case undo(until: ContinuousClock.Instant)
        case finishing(since: ContinuousClock.Instant)
        case archived(until: ContinuousClock.Instant)
    }

    private static let undoDuration: Duration = .seconds(5)
    private static let completionPause: Duration = .milliseconds(500)
    private static let confirmationDuration: Duration = .milliseconds(1_200)
    /// Far enough to start outside the button: its padding, one digit, and the width it is still losing.
    private static let secondsTravel: CGFloat = 44
    private let clock = ContinuousClock()

    @State private var phase = Phase.archive(stoppedProgress: 0)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var iconGeometry
    @ScaledMetric(relativeTo: .callout) private var iconSize = 18.0

    var body: some View {
        let label = presentation
        let stoppedProgress: Double = if case let .archive(progress) = phase { progress } else { 0 }

        Button(action: tap) {
            HStack(spacing: 8) {
                icon(label.symbol)
                Text(label.title)
                    .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
                if let deadline = label.deadline {
                    SecondsLeft(deadline: deadline)
                        // Lighter than the word, which says what the tap does.
                        .opacity(0.6)
                        // Slides through the button's right edge, which clips it while it is outside.
                        .transition(reduceMotion ? .identity : .asymmetric(
                            insertion: .offset(x: Self.secondsTravel),
                            removal: .offset(x: Self.secondsTravel).combined(with: .opacity)
                        ))
                }
            }
            .font(.system(.callout, design: .monospaced, weight: .medium))
            .foregroundStyle(GlassButtonStyle.ink)
            .fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(
            GlassButtonStyle(
                countdown: reduceMotion ? nil : label.deadline.map { ($0, Self.undoDuration) },
                stoppedProgress: stoppedProgress
            )
        )
        .disabled(!label.isEnabled)
        .accessibilityLabel(label.deadline == nil ? label.title : "Undo archive")
        .task(id: phase) {
            try? await finishAfterDeadline(phase)
        }
    }

    private func tap() {
        switch phase {
        case .archive:
            changePhase(to: .undo(until: clock.now.advanced(by: Self.undoDuration)))
        case let .undo(deadline):
            let remaining = clock.now.duration(to: deadline)
            guard remaining > .zero else { return }
            changePhase(to: .archive(stoppedProgress: remaining / Self.undoDuration))
        case .finishing, .archived:
            break
        }
    }

    private func changePhase(to nextPhase: Phase, with animation: Animation = GlassButtonStyle.spring) {
        withAnimation(reduceMotion ? nil : animation) {
            phase = nextPhase
        }
    }

    private func finishAfterDeadline(_ phase: Phase) async throws {
        switch phase {
        case .archive:
            return
        case let .undo(deadline):
            try await clock.sleep(until: deadline)
            try Task.checkCancellation()
            changePhase(to: .finishing(since: deadline))
        case let .finishing(deadline):
            let confirmationStart = deadline.advanced(by: Self.completionPause)
            try await clock.sleep(until: confirmationStart)
            try Task.checkCancellation()
            changePhase(to: .archived(until: confirmationStart.advanced(by: Self.confirmationDuration)))
        case let .archived(deadline):
            try await clock.sleep(until: deadline)
            try Task.checkCancellation()
            // Nobody tapped, so the button settles back quietly instead of bouncing.
            changePhase(to: .archive(stoppedProgress: 0), with: GlassButtonStyle.steady)
        }
    }

    private var presentation: (title: String, symbol: String, deadline: ContinuousClock.Instant?, isEnabled: Bool) {
        switch phase {
        case .archive: ("Archive", "archivebox", nil, true)
        case let .undo(deadline): ("Undo", "arrow.uturn.backward", deadline, true)
        case let .finishing(deadline): ("Undo", "arrow.uturn.backward", deadline, false)
        case .archived: ("Archived", "checkmark", nil, false)
        }
    }

    private func icon(_ symbol: String) -> some View {
        // Match each symbol to the same fixed slot as it fades in or out.
        Color.clear
            .frame(width: iconSize, height: iconSize)
            .matchedGeometryEffect(id: "icon", in: iconGeometry, properties: .position)
            .overlay {
                Image(systemName: symbol)
                    .imageScale(.medium)
                    .id(symbol)
                    .matchedGeometryEffect(id: "icon", in: iconGeometry, properties: .position, isSource: false)
                    .transition(reduceMotion ? .identity : AnyTransition(.blurReplace))
            }
            .accessibilityHidden(true)
    }
}

/// Whole seconds until the deadline, rolling down to 0.
private struct SecondsLeft: View {
    let deadline: ContinuousClock.Instant
    @State private var seconds: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(deadline: ContinuousClock.Instant) {
        self.deadline = deadline
        let remaining = ContinuousClock.now.duration(to: deadline) / .seconds(1)
        _seconds = State(initialValue: max(0, Int(remaining.rounded(.up))))
    }

    var body: some View {
        Text(seconds, format: .number)
            .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
            .task(id: deadline) {
                while seconds > 0 {
                    // Measured from the deadline, so it stays in step with the fill.
                    let next = seconds - 1
                    do { try await ContinuousClock().sleep(until: deadline.advanced(by: .seconds(-next))) } catch { return }
                    withAnimation(reduceMotion ? nil : GlassButtonStyle.steady) { seconds = next }
                }
            }
    }
}

#Preview{
  ArchiveButton()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.93, blue: 0.92),
                    Color(red: 0.80, green: 0.83, blue: 0.87)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
}
