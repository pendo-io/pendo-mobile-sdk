import SwiftUI
import Pendo

/// Steps 2–4 of a linear checkout. Each step is its own Pendo page (`.trackPage`) so a
/// multi-step walkthrough guide can follow the shopper through the flow.
struct CheckoutView: View {
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var pendo: PendoService
    @EnvironmentObject private var appState: AppState
    @Binding var path: [ShopRoute]

    enum Step: Int, CaseIterable {
        case shipping, payment, review
        var title: String {
            switch self {
            case .shipping: return "Shipping"
            case .payment: return "Payment"
            case .review: return "Review"
            }
        }
        var pageId: String { "checkout-step-\(rawValue + 2)-\(title.lowercased())" }
    }

    @State private var step: Step = .shipping
    @State private var fullName = ""
    @State private var street = ""
    @State private var city = ""
    @State private var zip = ""
    @State private var shippingMethod: Order.ShippingMethod = .standard
    @State private var paymentMethod: Order.PaymentMethod = .card
    @State private var cardNumber = ""
    @State private var expiry = ""
    @State private var cvv = ""
    @State private var saveCard = true
    @State private var acceptTerms = false
    @State private var isPlacingOrder = false

    private var address: String { "\(fullName), \(street), \(city) \(zip)" }
    private var tax: Double { shop.tax(shipping: shippingMethod.cost) }
    private var total: Double { shop.subtotal - shop.discount + shippingMethod.cost + tax }

    private var canContinue: Bool {
        switch step {
        case .shipping:
            return ![fullName, street, city, zip].contains { $0.trimmingCharacters(in: .whitespaces).isEmpty }
        case .payment:
            return paymentMethod != .card || (cardNumber.filter(\.isNumber).count >= 15 && expiry.count >= 4 && cvv.count >= 3)
        case .review:
            return acceptTerms && !isPlacingOrder
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            progress
            Form {
                switch step {
                case .shipping: shippingForm
                case .payment: paymentForm
                case .review: reviewSection
                }
            }
            .trackPage(pageId: step.pageId)
            .animation(.default, value: step)
        }
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(step != .shipping)
        .toolbar {
            if step != .shipping {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { goBack() } label: { Label("Back", systemImage: "chevron.left") }
                        .pendoTag("checkout-back")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: advance) {
                if isPlacingOrder {
                    ProgressView().tint(.white)
                } else {
                    Text(step == .review ? "Place order · \(Formatters.price(total))" : "Continue")
                }
            }
            .buttonStyle(PrimaryButtonStyle(isEnabled: canContinue))
            .disabled(!canContinue)
            .pendoTag("checkout-continue-\(step.title.lowercased())")
            .padding()
            .background(.bar)
        }
        .onAppear {
            if fullName.isEmpty { fullName = appState.currentUser?.name ?? "" }
        }
    }

    private var progress: some View {
        HStack(spacing: 6) {
            ForEach(Step.allCases, id: \.self) { item in
                VStack(spacing: 6) {
                    Capsule()
                        .fill(item.rawValue <= step.rawValue ? AnyShapeStyle(LinearGradient.brand) : AnyShapeStyle(Color.gray.opacity(0.25)))
                        .frame(height: 5)
                    Text(item.title)
                        .font(.caption.weight(item == step ? .bold : .regular))
                        .foregroundStyle(item == step ? .primary : .secondary)
                }
            }
        }
        .padding()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(step.rawValue + 1) of \(Step.allCases.count): \(step.title)")
    }

    @ViewBuilder
    private var shippingForm: some View {
        Section("Delivery address") {
            TextField("Full name", text: $fullName).textContentType(.name)
            TextField("Street address", text: $street).textContentType(.fullStreetAddress)
            TextField("City", text: $city).textContentType(.addressCity)
            TextField("ZIP code", text: $zip).textContentType(.postalCode).keyboardType(.numbersAndPunctuation)
        }
        // Mask the address in Session Replay; layout and taps are still recorded.
        .applyPendoSRPrivacy(.mask)

        Section("Delivery method") {
            Picker("Method", selection: $shippingMethod) {
                ForEach(Order.ShippingMethod.allCases) { method in
                    VStack(alignment: .leading) {
                        Text("\(method.rawValue) · \(method.cost == 0 ? "Free" : Formatters.price(method.cost))")
                        Text(method.eta).font(.caption).foregroundStyle(.secondary)
                    }
                    .tag(method)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            .pendoTag("checkout-shipping-method")
        }
    }

    @ViewBuilder
    private var paymentForm: some View {
        Section("Payment method") {
            Picker("Payment", selection: $paymentMethod) {
                ForEach(Order.PaymentMethod.allCases) { method in
                    Label(method.rawValue, systemImage: method.symbol).tag(method)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            .pendoTag("checkout-payment-method")
        }

        if paymentMethod == .card {
            Section {
                CardPreview(number: cardNumber, name: fullName, expiry: expiry)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                TextField("Card number", text: $cardNumber)
                    .keyboardType(.numberPad)
                    .textContentType(.creditCardNumber)
                HStack {
                    TextField("MM/YY", text: $expiry).keyboardType(.numbersAndPunctuation)
                    TextField("CVV", text: $cvv).keyboardType(.numberPad)
                }
                Toggle("Save card for next time", isOn: $saveCard)
            } header: {
                Text("Card details")
            } footer: {
                Text("Demo only — no payment is processed. Card fields are blocked from Session Replay.")
            }
            // Fully block payment details: rendered as a gray box, and taps are never captured.
            .applyPendoSRPrivacy(.block)
        } else if paymentMethod == .invoice {
            Section {
                Text("An invoice will be sent to the billing contact of \(appState.currentUser?.accountName ?? "your company").")
                    .font(.subheadline)
            }
        }
    }

    @ViewBuilder
    private var reviewSection: some View {
        Section("Items") {
            ForEach(shop.cart) { item in
                HStack {
                    Text("\(item.quantity) × \(item.product.name)")
                    Spacer()
                    Text(Formatters.price(item.lineTotal)).monospacedDigit()
                }
            }
        }
        Section("Delivery") {
            Text(address).applyPendoSRPrivacy(.mask)
            Text("\(shippingMethod.rawValue) — \(shippingMethod.eta)").foregroundStyle(.secondary)
        }
        Section("Payment") {
            Label(paymentMethod == .card ? "Card ending \(String(cardNumber.filter(\.isNumber).suffix(4)))" : paymentMethod.rawValue,
                  systemImage: paymentMethod.symbol)
        }
        Section("Total") {
            row("Subtotal", shop.subtotal)
            if shop.discount > 0 { row("Discount (\(shop.appliedPromo ?? ""))", -shop.discount) }
            row("Shipping", shippingMethod.cost)
            row("Tax", tax)
            row("Total", total, bold: true)
        }
        Section {
            Toggle("I agree to the terms of sale", isOn: $acceptTerms)
                .pendoTag("checkout-accept-terms")
        }
    }

    private func row(_ title: String, _ value: Double, bold: Bool = false) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(Formatters.price(value)).monospacedDigit()
        }
        .fontWeight(bold ? .bold : .regular)
    }

    private func advance() {
        pendo.track(.checkoutStepCompleted(step: step.title))
        if let next = Step(rawValue: step.rawValue + 1) {
            withAnimation { step = next }
            return
        }
        isPlacingOrder = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 900_000_000)
            let order = shop.placeOrder(shipping: shippingMethod, payment: paymentMethod, address: address)
            isPlacingOrder = false
            path = [.confirmation(order)]
        }
    }

    private func goBack() {
        if let previous = Step(rawValue: step.rawValue - 1) {
            withAnimation { step = previous }
        }
    }
}

struct CardPreview: View {
    let number: String
    let name: String
    let expiry: String

    private var formattedNumber: String {
        let digits = Array(number.filter(\.isNumber).prefix(16))
        let padded = digits.map(String.init) + Array(repeating: "•", count: max(0, 16 - digits.count))
        return stride(from: 0, to: 16, by: 4).map { padded[$0..<$0 + 4].joined() }.joined(separator: " ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Image(systemName: "wave.3.right").font(.title3)
                Spacer()
                Text("SHOWCASE").font(.caption.bold()).tracking(2)
            }
            Text(formattedNumber).font(.title3.monospaced().bold())
            HStack {
                Text(name.isEmpty ? "CARDHOLDER" : name.uppercased()).font(.caption.bold())
                Spacer()
                Text(expiry.isEmpty ? "MM/YY" : expiry).font(.caption.bold())
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(LinearGradient.brand, in: RoundedRectangle(cornerRadius: 18))
        .padding(.vertical, 8)
    }
}
