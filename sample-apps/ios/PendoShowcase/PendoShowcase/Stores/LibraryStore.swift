import Combine
import Foundation

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var bookmarks: Set<String> { didSet { Persistence.save(bookmarks, to: "bookmarks.json") } }
    @Published private(set) var readArticles: Set<String> { didSet { Persistence.save(readArticles, to: "read.json") } }
    @Published private(set) var ratings: [String: Bool] { didSet { Persistence.save(ratings, to: "ratings.json") } }

    let articles = SampleData.articles.sorted { $0.publishedAt > $1.publishedAt }
    private let pendo: PendoService

    init(pendo: PendoService? = nil) {
        self.pendo = pendo ?? .shared
        bookmarks = Persistence.load(Set<String>.self, from: "bookmarks.json") ?? []
        readArticles = Persistence.load(Set<String>.self, from: "read.json") ?? []
        ratings = Persistence.load([String: Bool].self, from: "ratings.json") ?? [:]
    }

    func article(id: String) -> Article? { articles.first { $0.id == id } }

    var featured: [Article] { articles.filter(\.isFeatured) }
    var bookmarked: [Article] { articles.filter { bookmarks.contains($0.id) } }

    func isBookmarked(_ article: Article) -> Bool { bookmarks.contains(article.id) }
    func isRead(_ article: Article) -> Bool { readArticles.contains(article.id) }

    func toggleBookmark(_ article: Article) {
        if bookmarks.contains(article.id) { bookmarks.remove(article.id) } else { bookmarks.insert(article.id) }
        pendo.track(.articleBookmarked(article, isBookmarked: bookmarks.contains(article.id)))
    }

    func markOpened(_ article: Article) {
        readArticles.insert(article.id)
        pendo.track(.articleOpened(article))
    }

    func rate(_ article: Article, helpful: Bool) {
        ratings[article.id] = helpful
        pendo.track(.articleRated(article, helpful: helpful))
    }

    func search(_ query: String, category: Article.Category?) -> [Article] {
        articles.filter { article in
            (category == nil || article.category == category) &&
            (query.isEmpty || article.title.localizedCaseInsensitiveContains(query) ||
             article.summary.localizedCaseInsensitiveContains(query))
        }
    }

    func reset() { bookmarks = []; readArticles = []; ratings = [:] }
}
