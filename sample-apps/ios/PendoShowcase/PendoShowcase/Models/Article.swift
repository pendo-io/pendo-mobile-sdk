import Foundation

struct Article: Identifiable, Codable, Hashable {
    enum Category: String, Codable, CaseIterable, Identifiable {
        case gettingStarted = "Getting Started", productTips = "Product Tips", analytics = "Analytics",
             guides = "In-App Guides", releaseNotes = "Release Notes"
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .gettingStarted: return "flag.checkered"
            case .productTips: return "lightbulb"
            case .analytics: return "chart.bar.xaxis"
            case .guides: return "text.bubble"
            case .releaseNotes: return "sparkles"
            }
        }
    }

    let id: String
    let title: String
    let summary: String
    let body: [String]
    let category: Category
    let author: String
    let readMinutes: Int
    let publishedAt: Date
    let isFeatured: Bool
}

struct FAQItem: Identifiable, Hashable {
    let id = UUID()
    let question: String
    let answer: String
}

struct Announcement: Identifiable, Hashable {
    let id: String
    let title: String
    let message: String
    let symbol: String
    let colorHex: String
}
