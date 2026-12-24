import SwiftUI
import Pendo

struct CartView: View {
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var pendo: PendoService
    @Binding var path: [ShopRoute]

    @State private var promoCode = ""
    @State private var promoMessage: (text: String, success: Bool)?

    var body: some View {
        Group {
            if shop.cart.isEmpty {
                EmptyStateView(symbol: "cart", title: "Your cart is empty",
                               message: "Browse the shop and add something you love.",
                               actionTitle: "Start shopping") { path.removeAll() }
            } else {
                List {
                    Section {
                        ForEach(shop.cart) { item in
                            CartRow(item: item)
                        }
                        .onDelete { offsets in
                            for item in offsets.map({ shop.cart[$0] }) { shop.remove(item) }
                        }
                    }

                    Section("Promo code") {
                        HStack {
                            TextField("e.g. WELCOME10", text: $promoCode)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                            Button("Apply") {
                                let ok = shop.applyPromo(promoCode)
                                promoMessage = ok ? ("Code applied!", true) : ("That code isn't valid.", false)
                            }
                            .disabled(promoCode.isEmpty)
                            .pendoTag("cart-apply-promo")
                        }
                        if let promoMessage {
                            Label(promoMessage.text, systemImage: promoMessage.success ? "checkmark.circle" : "xmark.circle")
                                .font(.footnote)
                                .foregroundStyle(promoMessage.success ? .green : .red)
                        }
                        if let applied = shop.appliedPromo {
                            HStack {
                                Badge(text: applied, color: .green)
                                Spacer()
                                Button("Remove", role: .destructive) { shop.clearPromo(); promoMessage = nil }
                                    .font(.footnote)
                            }
                        }
                    }

                    Section("Summary") {
                        summaryRow("Subtotal", shop.subtotal)
                        if shop.discount > 0 { summaryRow("Discount", -shop.discount, tint: .green) }
                        HStack {
                            Text("Shipping & tax").foregroundStyle(.secondary)
                            Spacer()
                            Text("Calculated at checkout").foregroundStyle(.secondary)
                        }
                        .font(.subheadline)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    Button {
                        pendo.track(.checkoutStarted(itemCount: shop.cartCount, total: shop.subtotal - shop.discount))
                        path.append(.checkout)
                    } label: {
                        Text("Checkout · \(Formatters.price(shop.subtotal - shop.discount))")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .pendoTag("cart-checkout")
                    .padding()
                    .background(.bar)
                }
            }
        }
        .navigationTitle("Cart")
        .toolbar { if !shop.cart.isEmpty { EditButton() } }
        .trackPage(pageId: "checkout-step-1-cart")
    }

    private func summaryRow(_ title: String, _ value: Double, tint: Color = .primary) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(Formatters.price(value)).foregroundStyle(tint).monospacedDigit()
        }
    }
}

struct CartRow: View {
    @EnvironmentObject private var shop: ShopStore
    let item: CartItem

    var body: some View {
        HStack(spacing: 12) {
            ProductArtwork(product: item.product, height: 60)
                .frame(width: 60)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.name).font(.headline)
                Text(Formatters.price(item.product.price)).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(Formatters.price(item.lineTotal)).font(.subheadline.bold()).monospacedDigit()
                HStack(spacing: 10) {
                    Button { shop.setQuantity(item.quantity - 1, for: item) } label: { Image(systemName: "minus.circle") }
                        .accessibilityLabel("Decrease quantity")
                    Text("\(item.quantity)").monospacedDigit()
                    Button { shop.setQuantity(item.quantity + 1, for: item) } label: { Image(systemName: "plus.circle") }
                        .accessibilityLabel("Increase quantity")
                        .disabled(item.quantity >= item.product.stock)
                }
                .buttonStyle(.borderless)
                .pendoTag("cart-quantity-\(item.product.id)")
            }
        }
        .padding(.vertical, 4)
    }
}
