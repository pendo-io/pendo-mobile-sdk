import Combine
import SwiftUI
import Pendo

/// A Pomodoro-style focus timer. Finishing a session sends "Focus Session Finished",
/// a good trigger for a celebratory guide or an NPS poll.
struct FocusTimerView: View {
    @EnvironmentObject private var store: TaskStore
    @Environment(\.dismiss) private var dismiss

    @State private var durationMinutes = 25
    @State private var remaining: TimeInterval = 25 * 60
    @State private var isRunning = false
    @State private var endDate: Date?
    @State private var finished = false

    private let presets = [5, 15, 25, 45]
    private let ticker = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    private var progress: Double { 1 - remaining / Double(durationMinutes * 60) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()
                ZStack {
                    Circle().stroke(Color.brand.opacity(0.15), lineWidth: 18)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(LinearGradient.brand, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.5), value: progress)
                    VStack(spacing: 6) {
                        Text(timeString).font(.system(size: 56, weight: .bold, design: .rounded)).monospacedDigit()
                        Text(finished ? "Session complete 🎉" : (isRunning ? "Stay focused" : "Ready"))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 260, height: 260)
                .accessibilityElement(children: .combine)

                if !isRunning {
                    HStack(spacing: 10) {
                        ForEach(presets, id: \.self) { minutes in
                            Button("\(minutes)m") { setDuration(minutes) }
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .foregroundStyle(durationMinutes == minutes ? .white : .primary)
                                .background(durationMinutes == minutes ? AnyShapeStyle(LinearGradient.brand) : AnyShapeStyle(Color.cardBackground), in: Capsule())
                                .pendoTag("focus-preset-\(minutes)")
                        }
                    }
                }

                HStack(spacing: 16) {
                    Button(isRunning ? "Pause" : (remaining < Double(durationMinutes * 60) ? "Resume" : "Start")) { toggle() }
                        .buttonStyle(PrimaryButtonStyle())
                        .pendoTag("focus-start-pause")
                    Button("Reset") { setDuration(durationMinutes) }
                        .buttonStyle(SecondaryButtonStyle())
                        .pendoTag("focus-reset")
                }
                .padding(.horizontal, 32)
                Spacer()
            }
            .padding()
            .navigationTitle("Focus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .onReceive(ticker) { _ in tick() }
            .trackPage(pageId: "focus-timer")
        }
    }

    private var timeString: String {
        let total = Int(remaining.rounded(.up))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    private func setDuration(_ minutes: Int) {
        durationMinutes = minutes
        remaining = Double(minutes * 60)
        isRunning = false
        endDate = nil
        finished = false
    }

    private func toggle() {
        if isRunning {
            isRunning = false
            endDate = nil
        } else {
            finished = false
            endDate = Date().addingTimeInterval(remaining)
            isRunning = true
        }
    }

    private func tick() {
        guard isRunning, let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
        if remaining == 0 {
            isRunning = false
            self.endDate = nil
            finished = true
            store.recordFocusSession(minutes: durationMinutes)
        }
    }
}
