import Combine
import Foundation

/// Cart, favourites and order history.
@MainActor
final class ShopStore: ObservableObject {
    @Published private(set) var cart: [CartItem] = [] { didSet { Persistence.save(cart, to: "cart.json") } }
    @Published private(set) var favorites: Set<String> = [] { didSet { Persistence.save(favorites, to: "favorites.json") } }
    @Published private(set) var orders: [Order] = [] { didSet { Persistence.save(orders, to: "orders.json") } }
    @Published private(set) var appliedPromo: String? = nil

    let products = SampleData.products
    private let pendo: PendoService
    static let taxRate = 0.0825

    init(pendo: PendoService? = nil) {
        self.pendo = pendo ?? .shared
        cart = Persistence.load([CartItem].self, from: "cart.json") ?? []
        favorites = Persistence.load(Set<String>.self, from: "favorites.json") ?? []
        orders = Persistence.load([Order].self, from: "orders.json") ?? []
    }

    // MARK: Catalogue

    func product(id: String) -> Product? { products.first { $0.id == id } }

    var featured: [Product] { products.filter { $0.isOnSale || $0.isNew }.prefix(6).map { $0 } }

    var favoriteProducts: [Product] { products.filter { favorites.contains($0.id) } }

    func isFavorite(_ product: Product) -> Bool { favorites.contains(product.id) }

    func toggleFavorite(_ product: Product) {
        if favorites.contains(product.id) { favorites.remove(product.id) } else { favorites.insert(product.id) }
        pendo.track(.productFavorited(product, isFavorite: favorites.contains(product.id)))
    }

    // MARK: Cart

    var cartCount: Int { cart.reduce(0) { $0 + $1.quantity } }
    var subtotal: Double { cart.reduce(0) { $0 + $1.lineTotal } }
    var discount: Double { appliedPromo.flatMap { SampleData.promoCodes[$0] }.map { subtotal * $0 } ?? 0 }

    func tax(shipping: Double) -> Double { ((subtotal - discount + shipping) * Self.taxRate * 100).rounded() / 100 }

    func add(_ product: Product, quantity: Int = 1) {
        guard product.stock > 0 else { return }
        if let index = cart.firstIndex(where: { $0.product.id == product.id }) {
            cart[index].quantity = min(cart[index].quantity + quantity, product.stock)
        } else {
            cart.append(CartItem(product: product, quantity: min(quantity, product.stock)))
        }
        pendo.track(.addedToCart(product, quantity: quantity))
    }

    func setQuantity(_ quantity: Int, for item: CartItem) {
        guard let index = cart.firstIndex(of: item) else { return }
        if quantity <= 0 {
            remove(item)
        } else {
            cart[index].quantity = min(quantity, item.product.stock)
        }
    }

    func remove(_ item: CartItem) {
        cart.removeAll { $0.id == item.id }
        pendo.track(.removedFromCart(item.product))
        if cart.isEmpty { appliedPromo = nil }
    }

    /// Returns true when the code is valid.
    @discardableResult
    func applyPromo(_ code: String) -> Bool {
        let normalized = code.trimmingCharacters(in: .whitespaces).uppercased()
        let valid = SampleData.promoCodes[normalized] != nil
        appliedPromo = valid ? normalized : nil
        pendo.track(.promoCodeApplied(code: normalized, success: valid))
        return valid
    }

    func clearPromo() { appliedPromo = nil }

    // MARK: Checkout

    func placeOrder(shipping: Order.ShippingMethod, payment: Order.PaymentMethod, address: String) -> Order {
        let order = Order(
            id: "ORD-" + String(Int(Date().timeIntervalSince1970) % 1_000_000),
            items: cart,
            subtotal: subtotal,
            discount: discount,
            shipping: shipping.cost,
            tax: tax(shipping: shipping.cost),
            shippingMethod: shipping,
            paymentMethod: payment,
            address: address,
            placedAt: Date(),
            status: .processing
        )
        orders.insert(order, at: 0)
        pendo.track(.orderPlaced(order))
        cart = []
        appliedPromo = nil
        return order
    }

    func reset() {
        cart = []; favorites = []; orders = []; appliedPromo = nil
    }
}
