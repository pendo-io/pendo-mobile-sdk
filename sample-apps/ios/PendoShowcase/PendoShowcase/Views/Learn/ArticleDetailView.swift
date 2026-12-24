import SwiftUI
import Pendo

struct ArticleDetailView: View {
    @EnvironmentObject private var library: LibraryStore
    let article: Article

    @State private var fontScale: CGFloat = 1

    private var related: [Article] {
        library.articles.filter { $0.category == article.category && $0.id != article.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Label(article.category.rawValue, systemImage: article.category.symbol)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.brand)
                Text(article.title).font(.largeTitle.bold())
                HStack(spacing: 8) {
                    Text(article.author)
                    Text("·")
                    Text(Formatters.relative.localizedString(for: article.publishedAt, relativeTo: Date()))
                    Text("·")
                    Text("\(article.readMinutes) min read")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                Divider()

                ForEach(article.body, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(.system(size: 17 * fontScale))
                        .lineSpacing(5)
                }

                helpfulCard

                if !related.isEmpty {
                    SectionHeader(title: "Related")
                    ForEach(related) { item in
                        NavigationLink(value: item) { ArticleRow(article: item) }.buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .background(Color.screenBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Menu {
                    Button("Smaller text") { fontScale = max(0.8, fontScale - 0.1) }
                    Button("Default size") { fontScale = 1 }
                    Button("Larger text") { fontScale = min(1.6, fontScale + 0.1) }
                } label: {
                    Image(systemName: "textformat.size")
                }
                .accessibilityLabel("Text size")
                .pendoTag("article-text-size")

                ShareLink(item: URL(string: "pendoshowcase://article/\(article.id)")!) {
                    Image(systemName: "square.and.arrow.up")
                }
                .pendoTag("article-share")

                Button { library.toggleBookmark(article) } label: {
                    Image(systemName: library.isBookmarked(article) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel("Bookmark")
                .pendoTag("article-bookmark")
            }
        }
        .trackPage(pageId: "article-\(article.id)")
        .onAppear { library.markOpened(article) }
    }

    private var helpfulCard: some View {
        VStack(spacing: 12) {
            if let rating = library.ratings[article.id] {
                Label(rating ? "Thanks for the feedback!" : "Thanks — we'll improve this article.",
                      systemImage: rating ? "hand.thumbsup.fill" : "hand.thumbsdown.fill")
                    .font(.subheadline.weight(.semibold))
            } else {
                Text("Was this article helpful?").font(.headline)
                HStack(spacing: 12) {
                    Button { library.rate(article, helpful: true) } label: { Label("Yes", systemImage: "hand.thumbsup") }
                        .buttonStyle(SecondaryButtonStyle())
                        .pendoTag("article-helpful-yes")
                    Button { library.rate(article, helpful: false) } label: { Label("No", systemImage: "hand.thumbsdown") }
                        .buttonStyle(SecondaryButtonStyle())
                        .pendoTag("article-helpful-no")
                }
            }
        }
        .frame(maxWidth: .infinity)
        .card()
    }
}
