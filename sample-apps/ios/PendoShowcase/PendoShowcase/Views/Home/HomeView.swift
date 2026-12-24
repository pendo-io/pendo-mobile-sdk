import SwiftUI
import Charts
import Pendo

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var pendo: PendoService
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var tasks: TaskStore
    @EnvironmentObject private var library: LibraryStore

    @State private var showConsole = false
    @State private var showNewTask = false
    @State private var showFeedback = false
    @State private var showNotifications = false
    @State private var dismissedAnnouncements: Set<String> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    greeting
                    PendoSetupBanner { showConsole = true }
                    announcements
                    stats
                    weeklyChart
                    quickActions
                    featuredProducts
                    continueReading
                }
                .padding()
            }
            .background(Color.screenBackground.ignoresSafeArea())
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showNotifications = true } label: {
                        Image(systemName: "bell.badge")
                    }
                    .accessibilityLabel("Notifications")
                    .pendoTag("home-notifications")
                }
            }
            .navigationDestination(for: Product.self) { ProductDetailView(product: $0) }
            .navigationDestination(for: Article.self) { ArticleDetailView(article: $0) }
            .sheet(isPresented: $showConsole) { NavigationStack { PendoConsoleView(showsDoneButton: true) } }
            .sheet(isPresented: $showNewTask) { TaskEditorView(task: nil) }
            .sheet(isPresented: $showFeedback) { NavigationStack { FeedbackView() } }
            .sheet(isPresented: $showNotifications) { NotificationsView() }
            .refreshable {
                // Pull to refresh: content may have changed without navigation, so ask Pendo to rescan.
                try? await Task.sleep(nanoseconds: 600_000_000)
                await MainActor.run { pendo.screenContentChanged() }
            }
        }
    }

    // MARK: Sections

    private var greeting: some View {
        HStack(spacing: 14) {
            AvatarView(initials: appState.currentUser?.initials ?? "G", size: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(greetingText).font(.subheadline).foregroundStyle(.secondary)
                Text(appState.currentUser?.firstName ?? "Guest").font(.title.bold())
                    // Visitor names shouldn't appear in Session Replay.
                    .applyPendoSRPrivacy(.mask)
            }
            Spacer()
            if let plan = appState.currentUser?.plan {
                Badge(text: plan.rawValue)
            }
        }
    }

    private var greetingText: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    @ViewBuilder
    private var announcements: some View {
        let visible = SampleData.announcements.filter { !dismissedAnnouncements.contains($0.id) }
        if !visible.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(visible) { item in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: item.symbol).font(.title2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title).font(.headline)
                                Text(item.message).font(.caption).opacity(0.9)
                            }
                            Spacer(minLength: 0)
                            Button {
                                withAnimation { _ = dismissedAnnouncements.insert(item.id) }
                            } label: {
                                Image(systemName: "xmark").font(.caption.bold())
                            }
                            .accessibilityLabel("Dismiss \(item.title)")
                            .pendoTag("home-announcement-dismiss-\(item.id)")
                        }
                        .foregroundStyle(.white)
                        .padding()
                        .frame(width: 290, alignment: .leading)
                        .background(LinearGradient.tinted(item.colorHex), in: RoundedRectangle(cornerRadius: 18))
                        .pendoTag("home-announcement-\(item.id)")
                    }
                }
            }
        }
    }

    private var stats: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(title: "Tasks due today", value: "\(tasks.dueTodayCount)", symbol: "calendar", tint: .orange)
            StatTile(title: "Completed today", value: "\(tasks.completedTodayCount)", symbol: "checkmark.seal", tint: .green)
            StatTile(title: "Focus minutes", value: "\(tasks.focusMinutesToday)", symbol: "timer", tint: .purple)
            StatTile(title: "Orders", value: "\(shop.orders.count)", symbol: "shippingbox", tint: .blue)
        }
    }

    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Weekly progress").font(.headline)
                Spacer()
                Text("\(Int(tasks.completionRate * 100))% complete")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Chart(tasks.weeklyCompletions) { entry in
                BarMark(
                    x: .value("Day", entry.day, unit: .day),
                    y: .value("Completed", entry.count)
                )
                .foregroundStyle(LinearGradient.brand)
                .cornerRadius(6)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .chartYAxis { AxisMarks(position: .leading) }
            .frame(height: 160)
        }
        .card()
        .pendoTag("home-weekly-chart")
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick actions")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                quickAction("New task", symbol: "plus.circle.fill", tint: .orange) { showNewTask = true }
                quickAction("Shop", symbol: "bag.fill", tint: .pink) { appState.selectedTab = .shop }
                quickAction("Learn", symbol: "book.fill", tint: .teal) { appState.selectedTab = .learn }
                quickAction("Feedback", symbol: "bubble.left.and.bubble.right.fill", tint: .indigo) { showFeedback = true }
            }
        }
    }

    private func quickAction(_ title: String, symbol: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button {
            pendo.track(.quickActionTapped(name: title))
            action()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(tint)
                    .frame(width: 54, height: 54)
                    .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 16))
                Text(title).font(.caption.weight(.medium)).foregroundStyle(.primary)
            }
        }
        .buttonStyle(.plain)
        .pendoTag("home-quick-\(title.lowercased().replacingOccurrences(of: " ", with: "-"))")
    }

    private var featuredProducts: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Deals for you", actionTitle: "See all") { appState.selectedTab = .shop }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(shop.featured) { product in
                        NavigationLink(value: product) {
                            VStack(alignment: .leading, spacing: 6) {
                                ProductArtwork(product: product, height: 110)
                                Text(product.name).font(.subheadline.bold()).lineLimit(1)
                                HStack(spacing: 6) {
                                    Text(Formatters.price(product.price)).font(.subheadline)
                                    if product.isOnSale { Badge(text: "-\(product.discountPercent)%", color: .red) }
                                }
                            }
                            .frame(width: 150)
                        }
                        .buttonStyle(.plain)
                        .pendoTag("home-featured-\(product.id)")
                    }
                }
            }
        }
    }

    private var continueReading: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Featured reading", actionTitle: "Library") { appState.selectedTab = .learn }
            ForEach(library.featured.prefix(3)) { article in
                NavigationLink(value: article) {
                    ArticleRow(article: article)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct NotificationsView: View {
    @Environment(\.dismiss) private var dismiss

    private struct Item: Identifiable {
        let symbol: String
        let title: String
        let time: String
        var id: String { title }
    }

    private let items: [Item] = [
        Item(symbol: "shippingbox.fill", title: "Your order has shipped", time: "2h ago"),
        Item(symbol: "checkmark.circle.fill", title: "You completed 3 tasks yesterday", time: "Yesterday"),
        Item(symbol: "sparkles", title: "New article: What's new in version 2.0", time: "2d ago"),
        Item(symbol: "gift.fill", title: "Holiday sale starts today — 25% off", time: "3d ago"),
    ]

    var body: some View {
        NavigationStack {
            List(items) { item in
                HStack(spacing: 12) {
                    Image(systemName: item.symbol).foregroundStyle(Color.brand).frame(width: 28)
                    VStack(alignment: .leading) {
                        Text(item.title).font(.subheadline)
                        Text(item.time).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}
