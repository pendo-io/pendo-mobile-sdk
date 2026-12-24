import SwiftUI
import Pendo

struct LearnView: View {
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var pendo: PendoService

    @State private var path = NavigationPath()
    @State private var search = ""
    @State private var category: Article.Category?
    @State private var showBookmarks = false

    private var results: [Article] { library.search(search, category: category) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if search.isEmpty && category == nil { featured }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            categoryButton(nil, title: "All", symbol: "square.grid.2x2")
                            ForEach(Article.Category.allCases) { categoryButton($0, title: $0.rawValue, symbol: $0.symbol) }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: category?.rawValue ?? "All articles")
                        if results.isEmpty {
                            EmptyStateView(symbol: "doc.text.magnifyingglass", title: "No articles",
                                           message: "Nothing matches “\(search)”.")
                        } else {
                            ForEach(results) { article in
                                NavigationLink(value: article) { ArticleRow(article: article) }
                                    .buttonStyle(.plain)
                                    .pendoTag("learn-article-\(article.id)")
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.screenBackground.ignoresSafeArea())
            .navigationTitle("Learn")
            .searchable(text: $search, prompt: "Search articles")
            .onSubmit(of: .search) {
                pendo.track(.searchPerformed(scope: "learn", query: search, resultCount: results.count))
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showBookmarks = true } label: {
                        Image(systemName: library.bookmarks.isEmpty ? "bookmark" : "bookmark.fill")
                    }
                    .accessibilityLabel("Bookmarks")
                    .pendoTag("learn-bookmarks")
                }
            }
            .navigationDestination(for: Article.self) { ArticleDetailView(article: $0) }
            .navigationDestination(isPresented: $showBookmarks) { BookmarksView() }
            .onChange(of: appState.pendingArticleId) { _ in openPendingArticle() }
            .onAppear(perform: openPendingArticle)
        }
    }

    private var featured: some View {
        TabView {
            ForEach(library.featured) { article in
                NavigationLink(value: article) {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient.brand
                        Image(systemName: article.category.symbol)
                            .font(.system(size: 120))
                            .foregroundStyle(.white.opacity(0.15))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                            .padding()
                        VStack(alignment: .leading, spacing: 6) {
                            Badge(text: article.category.rawValue, color: .white)
                            Text(article.title).font(.title2.bold()).multilineTextAlignment(.leading)
                            Text(article.summary).font(.subheadline).opacity(0.9).lineLimit(2)
                        }
                        .foregroundStyle(.white)
                        .padding(20)
                        .padding(.bottom, 16)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal, 2)
                }
                .buttonStyle(.plain)
                .pendoTag("learn-featured-\(article.id)")
            }
        }
        .tabViewStyle(.page)
        .frame(height: 220)
    }

    private func categoryButton(_ value: Article.Category?, title: String, symbol: String) -> some View {
        let isSelected = category == value
        return Button { withAnimation { category = value } } label: {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .white : .primary)
                .background(isSelected ? AnyShapeStyle(LinearGradient.brand) : AnyShapeStyle(Color.cardBackground), in: Capsule())
        }
        .buttonStyle(.plain)
        .pendoTag("learn-category-\(title.lowercased().replacingOccurrences(of: " ", with: "-"))")
    }

    private func openPendingArticle() {
        guard let id = appState.pendingArticleId, let article = library.article(id: id) else { return }
        appState.pendingArticleId = nil
        path = NavigationPath()
        path.append(article)
    }
}

struct ArticleRow: View {
    @EnvironmentObject private var library: LibraryStore
    let article: Article

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: article.category.symbol)
                .font(.title3)
                .foregroundStyle(Color.brand)
                .frame(width: 48, height: 48)
                .background(Color.brand.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(article.title).font(.headline).lineLimit(2)
                HStack(spacing: 6) {
                    Text(article.category.rawValue)
                    Text("·")
                    Text("\(article.readMinutes) min read")
                    if library.isRead(article) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            if library.isBookmarked(article) {
                Image(systemName: "bookmark.fill").foregroundStyle(Color.brand)
            }
        }
        .card(padding: 12)
    }
}

struct BookmarksView: View {
    @EnvironmentObject private var library: LibraryStore

    var body: some View {
        ScrollView {
            if library.bookmarked.isEmpty {
                EmptyStateView(symbol: "bookmark", title: "No bookmarks", message: "Save articles to read them later.")
            } else {
                VStack(spacing: 12) {
                    ForEach(library.bookmarked) { article in
                        NavigationLink(value: article) { ArticleRow(article: article) }.buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .background(Color.screenBackground.ignoresSafeArea())
        .navigationTitle("Bookmarks")
    }
}
