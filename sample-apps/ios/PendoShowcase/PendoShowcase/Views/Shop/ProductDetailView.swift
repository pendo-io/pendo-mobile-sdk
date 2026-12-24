import SwiftUI
import Pendo

struct ProductDetailView: View {
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var pendo: PendoService
    let product: Product
    var path: Binding<[ShopRoute]>?

    @State private var quantity = 1
    @State private var toast: String?
    @State private var selectedTab: InfoTab = .details

    enum InfoTab: String, CaseIterable, Identifiable {
        case details = "Details", shipping = "Shipping", reviews = "Reviews"
        var id: String { rawValue }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ProductArtwork(product: product, height: 280)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(product.category.rawValue.uppercased()).font(.caption.bold()).foregroundStyle(Color.brand)
                        Spacer()
                        if product.isNew { Badge(text: "New") }
                    }
                    Text(product.name).font(.largeTitle.bold())
                    Text(product.tagline).foregroundStyle(.secondary)
                    RatingView(rating: product.rating, reviewCount: product.reviewCount)
                }

                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(Formatters.price(product.price)).font(.title.bold())
                    if let original = product.originalPrice {
                        Text(Formatters.price(original)).strikethrough().foregroundStyle(.secondary)
                        Badge(text: "Save \(product.discountPercent)%", color: .red)
                    }
                }

                stockLabel

                Picker("Info", selection: $selectedTab) {
                    ForEach(InfoTab.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .pendoTag("product-info-tabs")

                Group {
                    switch selectedTab {
                    case .details:
                        Text(product.details)
                    case .shipping:
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Order.ShippingMethod.allCases) { method in
                                HStack {
                                    Text(method.rawValue).fontWeight(.medium)
                                    Spacer()
                                    Text(method.cost == 0 ? "Free" : Formatters.price(method.cost))
                                    Text("· \(method.eta)").foregroundStyle(.secondary)
                                }
                                .font(.subheadline)
                            }
                            Text("Free returns within 30 days.").font(.footnote).foregroundStyle(.secondary)
                        }
                    case .reviews:
                        VStack(alignment: .leading, spacing: 12) {
                            review("Love it", "Exactly as described and arrived quickly.", 5)
                            review("Great value", "Does everything I need. Battery could be better.", 4)
                            review("Solid", "Good build quality, setup took a minute.", 4)
                        }
                    }
                }
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
                // Content switches without navigation; ask Pendo to rescan so tooltips can anchor to it.
                .onChange(of: selectedTab) { _ in pendo.screenContentChanged() }
            }
            .padding()
            .padding(.bottom, 90)
        }
        .background(Color.screenBackground.ignoresSafeArea())
        .navigationTitle(product.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                ShareLink(item: URL(string: "pendoshowcase://product/\(product.id)")!) {
                    Image(systemName: "square.and.arrow.up")
                }
                .pendoTag("product-share")
                Button { shop.toggleFavorite(product) } label: {
                    Image(systemName: shop.isFavorite(product) ? "heart.fill" : "heart")
                }
                .accessibilityLabel("Favorite")
                .pendoTag("product-favorite")
            }
        }
        .safeAreaInset(edge: .bottom) { purchaseBar }
        .toast($toast)
        .trackPage(pageId: "product-detail")
        .onAppear { pendo.track(.productViewed(product)) }
    }

    @ViewBuilder
    private var stockLabel: some View {
        if product.stock == 0 {
            Label("Out of stock", systemImage: "xmark.circle").foregroundStyle(.red)
        } else if product.stock < 15 {
            Label("Only \(product.stock) left", systemImage: "exclamationmark.circle").foregroundStyle(.orange)
        } else {
            Label("In stock", systemImage: "checkmark.circle").foregroundStyle(.green)
        }
    }

    private func review(_ title: String, _ text: String, _ stars: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).fontWeight(.semibold)
                Spacer()
                RatingView(rating: Double(stars))
            }
            Text(text).font(.subheadline).foregroundStyle(.secondary)
        }
    }

    private var purchaseBar: some View {
        HStack(spacing: 14) {
            Stepper(value: $quantity, in: 1...max(1, min(product.stock, 10))) {
                Text("Qty \(quantity)").font(.subheadline.weight(.semibold)).monospacedDigit()
            }
            .frame(maxWidth: 150)
            .disabled(product.stock == 0)
            .pendoTag("product-quantity")

            Button {
                shop.add(product, quantity: quantity)
                toast = "Added \(quantity) × \(product.name)"
            } label: {
                Label(product.stock == 0 ? "Sold out" : "Add to cart", systemImage: "cart.badge.plus")
            }
            .buttonStyle(PrimaryButtonStyle(isEnabled: product.stock > 0))
            .disabled(product.stock == 0)
            .pendoTag("product-add-to-cart")
        }
        .padding()
        .background(.bar)
    }
}
