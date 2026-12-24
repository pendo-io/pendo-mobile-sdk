import Foundation

/// Every custom track event the app sends to Pendo, in one place.
///
/// Keeping names in an enum avoids typos that would otherwise create duplicate events in Pendo,
/// and documents the event catalogue for whoever sets up Track Events in the Pendo UI.
enum AnalyticsEvent {
    // Lifecycle & onboarding
    case onboardingCompleted(skipped: Bool, pagesViewed: Int)
    case signedIn(method: String)
    case signedOut

    // Commerce
    case productViewed(Product)
    case productFavorited(Product, isFavorite: Bool)
    case addedToCart(Product, quantity: Int)
    case removedFromCart(Product)
    case promoCodeApplied(code: String, success: Bool)
    case checkoutStarted(itemCount: Int, total: Double)
    case checkoutStepCompleted(step: String)
    case orderPlaced(Order)

    // Productivity
    case taskCreated(TaskItem)
    case taskCompleted(TaskItem)
    case taskDeleted(priority: String)
    case focusSessionFinished(minutes: Int)

    // Content
    case searchPerformed(scope: String, query: String, resultCount: Int)
    case articleOpened(Article)
    case articleBookmarked(Article, isBookmarked: Bool)
    case articleRated(Article, helpful: Bool)

    // Engagement
    case quickActionTapped(name: String)
    case featureFlagToggled(name: String, isOn: Bool)
    case feedbackSubmitted(category: String, rating: Int)
    case npsSubmitted(score: Int)
    case themeChanged(theme: String)
    case deepLinkOpened(route: String)

    // Free-form events from the Pendo Console
    case custom(name: String, properties: [String: Any])

    var name: String {
        switch self {
        case .onboardingCompleted: return "Onboarding Completed"
        case .signedIn: return "Signed In"
        case .signedOut: return "Signed Out"
        case .productViewed: return "Product Viewed"
        case .productFavorited: return "Product Favorited"
        case .addedToCart: return "Added To Cart"
        case .removedFromCart: return "Removed From Cart"
        case .promoCodeApplied: return "Promo Code Applied"
        case .checkoutStarted: return "Checkout Started"
        case .checkoutStepCompleted: return "Checkout Step Completed"
        case .orderPlaced: return "Order Placed"
        case .taskCreated: return "Task Created"
        case .taskCompleted: return "Task Completed"
        case .taskDeleted: return "Task Deleted"
        case .focusSessionFinished: return "Focus Session Finished"
        case .searchPerformed: return "Search Performed"
        case .articleOpened: return "Article Opened"
        case .articleBookmarked: return "Article Bookmarked"
        case .articleRated: return "Article Rated"
        case .quickActionTapped: return "Quick Action Tapped"
        case .featureFlagToggled: return "Feature Flag Toggled"
        case .feedbackSubmitted: return "Feedback Submitted"
        case .npsSubmitted: return "NPS Submitted"
        case .themeChanged: return "Theme Changed"
        case .deepLinkOpened: return "Deep Link Opened"
        case .custom(let name, _): return name
        }
    }

    /// Properties must be simple JSON-friendly values (String, number, Bool).
    var properties: [String: Any] {
        switch self {
        case let .onboardingCompleted(skipped, pages):
            return ["skipped": skipped, "pagesViewed": pages]
        case let .signedIn(method):
            return ["method": method]
        case .signedOut:
            return [:]
        case let .productViewed(p):
            return productProps(p)
        case let .productFavorited(p, fav):
            return productProps(p).merging(["isFavorite": fav]) { $1 }
        case let .addedToCart(p, qty):
            return productProps(p).merging(["quantity": qty]) { $1 }
        case let .removedFromCart(p):
            return productProps(p)
        case let .promoCodeApplied(code, success):
            return ["code": code.uppercased(), "success": success]
        case let .checkoutStarted(count, total):
            return ["itemCount": count, "total": total]
        case let .checkoutStepCompleted(step):
            return ["step": step]
        case let .orderPlaced(order):
            return ["orderId": order.id, "total": order.total, "itemCount": order.itemCount,
                    "shippingMethod": order.shippingMethod.rawValue, "paymentMethod": order.paymentMethod.rawValue]
        case let .taskCreated(t):
            return ["priority": t.priority.rawValue, "category": t.category.rawValue, "hasDueDate": t.dueDate != nil]
        case let .taskCompleted(t):
            return ["priority": t.priority.rawValue, "category": t.category.rawValue]
        case let .taskDeleted(priority):
            return ["priority": priority]
        case let .focusSessionFinished(minutes):
            return ["minutes": minutes]
        case let .searchPerformed(scope, query, count):
            return ["scope": scope, "queryLength": query.count, "resultCount": count]
        case let .articleOpened(a):
            return ["articleId": a.id, "category": a.category.rawValue, "readMinutes": a.readMinutes]
        case let .articleBookmarked(a, b):
            return ["articleId": a.id, "isBookmarked": b]
        case let .articleRated(a, helpful):
            return ["articleId": a.id, "helpful": helpful]
        case let .quickActionTapped(name):
            return ["action": name]
        case let .featureFlagToggled(name, isOn):
            return ["flag": name, "isOn": isOn]
        case let .feedbackSubmitted(category, rating):
            return ["category": category, "rating": rating]
        case let .npsSubmitted(score):
            return ["score": score]
        case let .themeChanged(theme):
            return ["theme": theme]
        case let .deepLinkOpened(route):
            return ["route": route]
        case let .custom(_, props):
            return props
        }
    }

    private func productProps(_ p: Product) -> [String: Any] {
        ["productId": p.id, "name": p.name, "category": p.category.rawValue, "price": p.price]
    }
}
