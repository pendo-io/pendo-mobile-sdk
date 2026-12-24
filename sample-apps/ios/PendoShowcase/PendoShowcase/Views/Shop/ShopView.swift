import SwiftUI
import Pendo

enum ShopRoute: Hashable {
    case product(Product)
    case cart
    case checkout
    case confirmation(Order)
    case orders
    case favorites
}

struct ShopView: View {
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var pendo: PendoService

    @State private var path: [ShopRoute] = []
    @State private var search = ""
    @State private var category: Product.Category?
    @State private var sort: Sort = .featured
    @State private var onlyInStock = false
    @State private var showFilters = false

    enum Sort: String, CaseIterable, Identifiable {
        case featured = "Featured", priceLow = "Price: low to high", priceHigh = "Price: high to low", rating = "Top rated"
        var id: String { rawValue }
    }

    private var results: [Product] {
        var list = shop.products.filter { product in
            (category == nil || product.category == category) &&
            (!onlyInStock || product.stock > 0) &&
            (search.isEmpty || product.name.localizedCaseInsensitiveContains(search) ||
             product.tagline.localizedCaseInsensitiveContains(search))
        }
        switch sort {
        case .featured: list.sort { ($0.isNew ? 1 : 0, $0.reviewCount) > ($1.isNew ? 1 : 0, $1.reviewCount) }
        case .priceLow: list.sort { $0.price < $1.price }
        case .priceHigh: list.sort { $0.price > $1.price }
        case .rating: list.sort { $0.rating > $1.rating }
        }
        return list
    }

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 14)]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    categoryChips
                    if results.isEmpty {
                        EmptyStateView(symbol: "magnifyingglass", title: "No products found",
                                       message: "Try a different search or clear your filters.",
                                       actionTitle: "Clear filters") {
                            search = ""; category = nil; onlyInStock = false
                        }
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(results) { product in
                                NavigationLink(value: ShopRoute.product(product)) {
                                    ProductCard(product: product)
                                }
                                .buttonStyle(.plain)
                                .pendoTag("shop-product-\(product.id)")
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.screenBackground.ignoresSafeArea())
            .navigationTitle("Shop")
            .searchable(text: $search, prompt: "Search products")
            .onSubmit(of: .search) {
                pendo.track(.searchPerformed(scope: "shop", query: search, resultCount: results.count))
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Menu {
                        Picker("Sort", selection: $sort) {
                            ForEach(Sort.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Toggle("In stock only", isOn: $onlyInStock)
                        Divider()
                        Button { path.append(.favorites) } label: { Label("Favorites", systemImage: "heart") }
                        Button { path.append(.orders) } label: { Label("Order history", systemImage: "clock.arrow.circlepath") }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityLabel("Sort and filter")
                    // Menus aren't auto-tagged; tag the trigger so Pendo can record taps.
                    .pendoTag("shop-filter-menu")

                    Button { path.append(.cart) } label: {
                        Image(systemName: "cart")
                            .overlay(alignment: .topTrailing) {
                                if shop.cartCount > 0 {
                                    Text("\(shop.cartCount)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.white)
                                        .padding(4)
                                        .background(Color.red, in: Circle())
                                        .offset(x: 10, y: -10)
                                }
                            }
                    }
                    .accessibilityLabel("Cart, \(shop.cartCount) items")
                    .pendoTag("shop-cart-button")
                }
            }
            .navigationDestination(for: ShopRoute.self) { route in
                switch route {
                case .product(let product): ProductDetailView(product: product, path: $path)
                case .cart: CartView(path: $path)
                case .checkout: CheckoutView(path: $path)
                case .confirmation(let order): OrderConfirmationView(order: order, path: $path)
                case .orders: OrderHistoryView()
                case .favorites: FavoritesView()
                }
            }
            .navigationDestination(for: Product.self) { ProductDetailView(product: $0, path: $path) }
            .onChange(of: appState.pendingProductId) { _ in openPendingProduct() }
            .onAppear(perform: openPendingProduct)
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "All", symbol: "square.grid.2x2", isSelected: category == nil) { category = nil }
                ForEach(Product.Category.allCases) { item in
                    chip(title: item.rawValue, symbol: item.symbol, isSelected: category == item) {
                        category = category == item ? nil : item
                    }
                }
            }
        }
    }

    private func chip(title: String, symbol: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: { withAnimation(.easeInOut(duration: 0.2)) { action() } }) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .white : .primary)
                .background(isSelected ? AnyShapeStyle(LinearGradient.brand) : AnyShapeStyle(Color.cardBackground), in: Capsule())
        }
        .buttonStyle(.plain)
        .pendoTag("shop-category-\(title.lowercased())")
    }

    private func openPendingProduct() {
        guard let id = appState.pendingProductId, let product = shop.product(id: id) else { return }
        appState.pendingProductId = nil
        path = [.product(product)]
    }
}

struct ProductCard: View {
    @EnvironmentObject private var shop: ShopStore
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ProductArtwork(product: product)
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 4) {
                        if product.isNew { Badge(text: "New", color: .white) }
                        if product.isOnSale { Badge(text: "-\(product.discountPercent)%", color: .white) }
                    }
                    .padding(8)
                }
                .overlay(alignment: .topTrailing) {
                    Button { shop.toggleFavorite(product) } label: {
                        Image(systemName: shop.isFavorite(product) ? "heart.fill" : "heart")
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(.black.opacity(0.2), in: Circle())
                    }
                    .padding(8)
                    .accessibilityLabel(shop.isFavorite(product) ? "Remove from favorites" : "Add to favorites")
                    .pendoTag("product-card-favorite")
                }
            Text(product.name).font(.headline).lineLimit(1)
            Text(product.tagline).font(.caption).foregroundStyle(.secondary).lineLimit(2, reservesSpace: true)
            RatingView(rating: product.rating)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(Formatters.price(product.price)).font(.headline)
                if let original = product.originalPrice {
                    Text(Formatters.price(original)).font(.caption).strikethrough().foregroundStyle(.secondary)
                }
                Spacer()
                if product.stock == 0 {
                    Text("Sold out").font(.caption2.bold()).foregroundStyle(.red)
                }
            }
        }
        .card(padding: 10)
    }
}
