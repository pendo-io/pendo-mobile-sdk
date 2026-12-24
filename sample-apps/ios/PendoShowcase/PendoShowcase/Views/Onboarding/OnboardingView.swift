import SwiftUI
import Pendo

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var pendo: PendoService
    @State private var page = 0
    @State private var maxPageViewed = 0

    private struct Page: Identifiable {
        let id: Int
        let symbol: String
        let title: String
        let message: String
    }

    private let pages: [Page] = [
        Page(id: 0, symbol: "sparkles", title: "Welcome to Pendo Showcase",
             message: "A feature-rich sample app for exploring the Pendo Mobile SDK: analytics, guides and Session Replay."),
        Page(id: 1, symbol: "bag.fill", title: "Real flows to tag",
             message: "Shop a catalogue, run a four-step checkout, manage tasks and read articles. Every screen is ready for Pendo."),
        Page(id: 2, symbol: "text.bubble.fill", title: "Guides everywhere",
             message: "Pair your device from Pendo's designer, tag pages and features, then target walkthroughs and tooltips."),
        Page(id: 3, symbol: "chart.xyaxis.line", title: "See what's sent",
             message: "The Pendo Console in Profile shows every SDK call and track event, live."),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button("Skip") { finish(skipped: true) }
                    .font(.subheadline.weight(.semibold))
                    .pendoTag("onboarding-skip")
                    .opacity(page == pages.count - 1 ? 0 : 1)
            }
            .padding()

            TabView(selection: $page) {
                ForEach(pages) { item in
                    VStack(spacing: 24) {
                        Spacer()
                        Image(systemName: item.symbol)
                            .font(.system(size: 88))
                            .foregroundStyle(LinearGradient.brand)
                            .frame(width: 180, height: 180)
                            .background(Color.brand.opacity(0.1), in: Circle())
                        Text(item.title)
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text(item.message)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                        Spacer()
                        Spacer()
                    }
                    .padding(.horizontal, 28)
                    .tag(item.id)
                    // Each onboarding card is its own page in Pendo so guides can target a specific step.
                    .trackPage(pageId: "onboarding-step-\(item.id + 1)")
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .onChange(of: page) { newValue in maxPageViewed = max(maxPageViewed, newValue) }

            Button(page == pages.count - 1 ? "Get started" : "Next") {
                if page < pages.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    finish(skipped: false)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .pendoTag("onboarding-primary")
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.screenBackground.ignoresSafeArea())
    }

    private func finish(skipped: Bool) {
        pendo.track(.onboardingCompleted(skipped: skipped, pagesViewed: maxPageViewed + 1))
        appState.hasCompletedOnboarding = true
    }
}
