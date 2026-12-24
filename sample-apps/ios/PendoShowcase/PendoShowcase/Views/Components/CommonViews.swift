import SwiftUI

struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack {
            Text(title).font(.title3.bold())
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action).font(.subheadline.weight(.semibold))
            }
        }
    }
}

struct Badge: View {
    let text: String
    var color: Color = .brand

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(color)
            .background(color.opacity(0.14), in: Capsule())
    }
}

struct RatingView: View {
    let rating: Double
    var reviewCount: Int?

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<5) { index in
                Image(systemName: symbol(for: index))
                    .foregroundStyle(.yellow)
            }
            Text(String(format: "%.1f", rating)).fontWeight(.semibold).padding(.leading, 4)
            if let reviewCount {
                Text("(\(reviewCount.formatted()))").foregroundStyle(.secondary)
            }
        }
        .font(.caption)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rated \(String(format: "%.1f", rating)) out of 5")
    }

    private func symbol(for index: Int) -> String {
        let value = rating - Double(index)
        if value >= 0.75 { return "star.fill" }
        if value >= 0.25 { return "star.leadinghalf.filled" }
        return "star"
    }
}

struct ProductArtwork: View {
    let product: Product
    var height: CGFloat = 140

    var body: some View {
        ZStack {
            LinearGradient.tinted(product.colorHex)
            Image(systemName: product.symbol)
                .resizable()
                .scaledToFit()
                .frame(height: height * 0.45)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.2), radius: 6, y: 4)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 48))
                .foregroundStyle(LinearGradient.brand)
            Text(title).font(.title3.bold())
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(maxWidth: 240)
                    .padding(.top, 6)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

struct StatTile: View {
    let title: String
    let value: String
    let symbol: String
    var tint: Color = .brand

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
            Text(value).font(.title2.bold()).contentTransition(.numericText())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 14)
        .accessibilityElement(children: .combine)
    }
}

struct AvatarView: View {
    let initials: String
    var size: CGFloat = 44

    var body: some View {
        Text(initials.isEmpty ? "?" : initials)
            .font(.system(size: size * 0.38, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(LinearGradient.brand, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Shown at the top of Home while no Pendo API key is configured.
struct PendoSetupBanner: View {
    @EnvironmentObject private var pendo: PendoService
    var onOpenConsole: () -> Void

    var body: some View {
        if pendo.status == .notConfigured || pendo.status == .failed {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: pendo.status == .failed ? "exclamationmark.triangle.fill" : "key.fill")
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 4) {
                    Text(pendo.status == .failed ? "Pendo couldn't connect" : "Pendo isn't configured yet")
                        .font(.subheadline.bold())
                    Text("Add your Public App ID in Config/Pendo.xcconfig, or paste it in the Pendo Console.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Open Pendo Console", action: onOpenConsole)
                        .font(.caption.bold())
                        .padding(.top, 2)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }
    }
}

/// Toast-style confirmation overlay.
struct ToastModifier: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let message {
                Label(message, systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(.ultraThickMaterial, in: Capsule())
                    .shadow(radius: 8)
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: message) {
                        try? await Task.sleep(nanoseconds: 1_800_000_000)
                        withAnimation { self.message = nil }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: message)
    }
}

extension View {
    func toast(_ message: Binding<String?>) -> some View { modifier(ToastModifier(message: message)) }
}
