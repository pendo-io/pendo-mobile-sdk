import SwiftUI
import Pendo

struct HelpCenterView: View {
    @EnvironmentObject private var pendo: PendoService
    @State private var search = ""
    @State private var expanded: Set<UUID> = []
    @State private var showContact = false

    private var results: [FAQItem] {
        search.isEmpty ? SampleData.faqs : SampleData.faqs.filter {
            $0.question.localizedCaseInsensitiveContains(search) || $0.answer.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        List {
            Section("Frequently asked questions") {
                if results.isEmpty {
                    Text("No answers match “\(search)”.").foregroundStyle(.secondary)
                }
                ForEach(results) { item in
                    DisclosureGroup(isExpanded: Binding(
                        get: { expanded.contains(item.id) },
                        set: { if $0 { expanded.insert(item.id) } else { expanded.remove(item.id) } }
                    )) {
                        Text(item.answer).font(.subheadline).foregroundStyle(.secondary)
                    } label: {
                        Text(item.question).font(.subheadline.weight(.medium))
                    }
                    .pendoTag("faq-item")
                }
            }

            Section("Still need help?") {
                Button { showContact = true } label: { Label("Contact support", systemImage: "envelope") }
                    .pendoTag("help-contact")
                Link(destination: URL(string: "https://support.pendo.io")!) {
                    Label("Visit Pendo Help Center", systemImage: "safari")
                }
                Link(destination: URL(string: "https://github.com/pendo-io/pendo-mobile-sdk/issues")!) {
                    Label("Report an SDK issue", systemImage: "ladybug")
                }
            }
        }
        .navigationTitle("Help center")
        .searchable(text: $search, prompt: "Search help")
        .onSubmit(of: .search) {
            pendo.track(.searchPerformed(scope: "help", query: search, resultCount: results.count))
        }
        .sheet(isPresented: $showContact) { NavigationStack { FeedbackView(initialCategory: .support) } }
    }
}

struct FeedbackView: View {
    enum Category: String, CaseIterable, Identifiable {
        case idea = "Idea", bug = "Bug", praise = "Praise", support = "Support"
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .idea: return "lightbulb"
            case .bug: return "ladybug"
            case .praise: return "hand.thumbsup"
            case .support: return "lifepreserver"
            }
        }
    }

    @EnvironmentObject private var pendo: PendoService
    @Environment(\.dismiss) private var dismiss

    @State private var category: Category
    @State private var rating = 4
    @State private var message = ""
    @State private var includeDiagnostics = true
    @State private var npsScore: Int?
    @State private var submitted = false

    init(initialCategory: Category = .idea) {
        _category = State(initialValue: initialCategory)
    }

    var body: some View {
        Form {
            if submitted {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "heart.circle.fill").font(.system(size: 60)).foregroundStyle(LinearGradient.brand)
                        Text("Thank you!").font(.title2.bold())
                        Text("Your feedback helps us improve.").foregroundStyle(.secondary)
                        Button("Done") { dismiss() }.buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
            } else {
                Section("Type") {
                    Picker("Category", selection: $category) {
                        ForEach(Category.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .pendoTag("feedback-category")
                }

                Section("How is your experience?") {
                    HStack {
                        ForEach(1...5, id: \.self) { value in
                            Button { rating = value } label: {
                                Image(systemName: value <= rating ? "star.fill" : "star")
                                    .font(.title2)
                                    .foregroundStyle(.yellow)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("\(value) stars")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .pendoTag("feedback-rating")
                }

                Section("Tell us more") {
                    TextField("Your message", text: $message, axis: .vertical)
                        .lineLimit(4...8)
                    Toggle("Include device diagnostics", isOn: $includeDiagnostics)
                }

                Section {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 11), spacing: 4) {
                        ForEach(0...10, id: \.self) { score in
                            Button("\(score)") { npsScore = score }
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity, minHeight: 32)
                                .foregroundStyle(npsScore == score ? .white : .primary)
                                .background(npsScore == score ? Color.brand : Color.gray.opacity(0.15), in: RoundedRectangle(cornerRadius: 6))
                                .buttonStyle(.borderless)
                        }
                    }
                    .pendoTag("feedback-nps")
                } header: {
                    Text("How likely are you to recommend us?")
                } footer: {
                    HStack { Text("Not likely"); Spacer(); Text("Very likely") }
                }

                Section {
                    Button("Submit feedback", action: submit)
                        .buttonStyle(PrimaryButtonStyle(isEnabled: !message.isEmpty || npsScore != nil))
                        .disabled(message.isEmpty && npsScore == nil)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .pendoTag("feedback-submit")
                }
            }
        }
        .navigationTitle("Feedback")
        .navigationBarTitleDisplayMode(.inline)
        .trackPage(pageId: "feedback-form")
    }

    private func submit() {
        pendo.track(.feedbackSubmitted(category: category.rawValue, rating: rating))
        if let npsScore { pendo.track(.npsSubmitted(score: npsScore)) }
        withAnimation { submitted = true }
    }
}
