import SwiftUI
import Pendo

struct OrderConfirmationView: View {
    let order: Order
    @Binding var path: [ShopRoute]
    @State private var animate = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 90))
                    .foregroundStyle(LinearGradient.brand)
                    .scaleEffect(animate ? 1 : 0.4)
                    .opacity(animate ? 1 : 0)
                Text("Order placed!").font(.largeTitle.bold())
                Text("Thanks for your purchase. We'll let you know when it ships.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 10) {
                    detail("Order number", order.id)
                    detail("Items", "\(order.itemCount)")
                    detail("Delivery", order.shippingMethod.eta)
                    detail("Total", Formatters.price(order.total))
                }
                .card()

                Button("Continue shopping") { path.removeAll() }
                    .buttonStyle(PrimaryButtonStyle())
                    .pendoTag("confirmation-continue")
                Button("View order history") { path = [.orders] }
                    .buttonStyle(SecondaryButtonStyle())
                    .pendoTag("confirmation-history")
            }
            .padding(24)
        }
        .navigationBarBackButtonHidden()
        .navigationTitle("Confirmation")
        .navigationBarTitleDisplayMode(.inline)
        .trackPage(pageId: "checkout-confirmation")
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { animate = true } }
    }

    private func detail(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
    }
}

struct OrderHistoryView: View {
    @EnvironmentObject private var shop: ShopStore

    var body: some View {
        Group {
            if shop.orders.isEmpty {
                EmptyStateView(symbol: "shippingbox", title: "No orders yet", message: "Orders you place will appear here.")
            } else {
                List(shop.orders) { order in
                    DisclosureGroup {
                        ForEach(order.items) { item in
                            HStack {
                                Text("\(item.quantity) × \(item.product.name)")
                                Spacer()
                                Text(Formatters.price(item.lineTotal)).foregroundStyle(.secondary)
                            }
                            .font(.subheadline)
                        }
                        HStack {
                            Text(order.paymentMethod.rawValue)
                            Spacer()
                            Text(order.shippingMethod.rawValue)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(order.id).font(.headline)
                                Spacer()
                                Text(Formatters.price(order.total)).font(.headline).monospacedDigit()
                            }
                            HStack {
                                Badge(text: order.status.rawValue, color: .blue)
                                Text(order.placedAt, style: .date).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .pendoTag("order-history-row")
                }
            }
        }
        .navigationTitle("Orders")
    }
}

struct FavoritesView: View {
    @EnvironmentObject private var shop: ShopStore

    var body: some View {
        Group {
            if shop.favoriteProducts.isEmpty {
                EmptyStateView(symbol: "heart", title: "No favorites yet", message: "Tap the heart on any product to save it here.")
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 14)], spacing: 14) {
                        ForEach(shop.favoriteProducts) { product in
                            NavigationLink(value: ShopRoute.product(product)) { ProductCard(product: product) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
                .background(Color.screenBackground.ignoresSafeArea())
            }
        }
        .navigationTitle("Favorites")
    }
}
