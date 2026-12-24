import Foundation

struct Product: Identifiable, Codable, Hashable {
    enum Category: String, Codable, CaseIterable, Identifiable {
        case audio = "Audio", wearables = "Wearables", home = "Home", workspace = "Workspace", outdoor = "Outdoor"
        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .audio: return "headphones"
            case .wearables: return "applewatch"
            case .home: return "lamp.desk"
            case .workspace: return "keyboard"
            case .outdoor: return "backpack"
            }
        }
    }

    let id: String
    let name: String
    let tagline: String
    let details: String
    let category: Category
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCount: Int
    let symbol: String
    let colorHex: String
    let stock: Int
    let isNew: Bool

    var isOnSale: Bool { originalPrice != nil }
    var discountPercent: Int {
        guard let originalPrice, originalPrice > 0 else { return 0 }
        return Int(((originalPrice - price) / originalPrice * 100).rounded())
    }
}

struct CartItem: Identifiable, Codable, Hashable {
    var id: String { product.id }
    let product: Product
    var quantity: Int
    var lineTotal: Double { product.price * Double(quantity) }
}

struct Order: Identifiable, Codable, Hashable {
    enum ShippingMethod: String, Codable, CaseIterable, Identifiable {
        case standard = "Standard", express = "Express", pickup = "Store pickup"
        var id: String { rawValue }
        var cost: Double {
            switch self {
            case .standard: return 4.99
            case .express: return 14.99
            case .pickup: return 0
            }
        }
        var eta: String {
            switch self {
            case .standard: return "3–5 business days"
            case .express: return "Next business day"
            case .pickup: return "Ready in 2 hours"
            }
        }
    }

    enum PaymentMethod: String, Codable, CaseIterable, Identifiable {
        case card = "Credit card", applePay = "Apple Pay", invoice = "Company invoice"
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .card: return "creditcard"
            case .applePay: return "apple.logo"
            case .invoice: return "doc.text"
            }
        }
    }

    enum Status: String, Codable {
        case processing = "Processing", shipped = "Shipped", delivered = "Delivered"
    }

    let id: String
    let items: [CartItem]
    let subtotal: Double
    let discount: Double
    let shipping: Double
    let tax: Double
    let shippingMethod: ShippingMethod
    let paymentMethod: PaymentMethod
    let address: String
    let placedAt: Date
    var status: Status

    var total: Double { subtotal - discount + shipping + tax }
    var itemCount: Int { items.reduce(0) { $0 + $1.quantity } }
}
