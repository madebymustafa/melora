import SwiftUI

// MARK: - Plan

/// Subscription options shown on the Get Premium screen. Mock data only.
enum PremiumPlan: CaseIterable, Identifiable {
    case yearly, monthly, lifetime

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .yearly: "Yearly"
        case .monthly: "Monthly"
        case .lifetime: "Lifetime"
        }
    }

    var details: [LocalizedStringKey] {
        switch self {
        case .yearly: ["Share with friends & family"]
        case .monthly: ["Individual plan only"]
        case .lifetime: ["One-time payment", "Share with friends & family", "Pay once, use forever"]
        }
    }

    var price: LocalizedStringKey {
        switch self {
        case .yearly: "$29.99 / year"
        case .monthly: "$4.99 / month"
        case .lifetime: "$199"
        }
    }

    var originalPrice: LocalizedStringKey? { self == .yearly ? "$59.99 / year" : nil }
}

// MARK: - Palette

/// The design shows this sheet on a fixed dark surface in both appearances.
private enum PremiumPalette {
    static let background = Color(hex: 0x0C0C0C)
    static let page = Color(hex: 0x121316)
    static let elevated = Color(hex: 0x1C1D20)
    static let border = Color(hex: 0x373942)
    static let muted = Color(hex: 0x26292D)
    static let primary = Color(hex: 0xF3F3F3)
    static let text = Color(hex: 0xFAFAFA)
    static let discountFill = Color(hex: 0xFECDD3)
    static let discountText = Color(hex: 0xBE123C)
}

// MARK: - View

/// Plan picker. The buy button calls `onPurchase`; wire it to StoreKit in your own app.
struct GetPremiumView: View {
    var onPurchase: () -> Void
    var onClose: () -> Void

    @State private var selected: PremiumPlan = .yearly

    var body: some View {
        ZStack(alignment: .top) {
            PremiumPalette.background.ignoresSafeArea()

            VStack(spacing: 28) {
                header
                logo
                    .appear(delay: 0.05, scale: 0.8)
                VStack(spacing: Spacing.xs) {
                    Text("Choose the plan that fits you best")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(PremiumPalette.text.opacity(0.9))
                    Text("Switch or cancel anytime, no commitment")
                        .font(.system(size: 14))
                        .foregroundStyle(PremiumPalette.text.opacity(0.7))
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .appear(delay: 0.12)

                plans
                Spacer(minLength: 0)
            }
            .padding(.top, 56)
            .padding(.horizontal, Spacing.md)

            payButton
                .padding(.horizontal, Spacing.md)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, Spacing.md)
                .appear(delay: 0.5, scale: 0.96, offset: 30)
        }
        .ignoresSafeArea(edges: .bottom)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var header: some View {
        HStack {
            Spacer()
            Button(action: onClose) {
                KitIcon("xmark", size: 14)
                    .foregroundStyle(PremiumPalette.text)
                    .frame(width: 40, height: 40)
                    .background(PremiumPalette.muted, in: Circle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Close")
        }
        .frame(height: 40)
        .appear()
    }

    /// 100 pt glass logo disc (the bitmap includes its soft drop shadow, 24 pt on each side).
    private var logo: some View {
        Color.clear
            .frame(width: 100, height: 120)
            .overlay(alignment: .top) {
                Image("premium-logo")
                    .resizable()
                    .frame(width: 148, height: 148)
            }
    }

    private var plans: some View {
        VStack(spacing: Spacing.md) {
            ForEach(Array(PremiumPlan.allCases.enumerated()), id: \.element) { index, plan in
                PremiumPlanCard(plan: plan, isSelected: selected == plan) {
                    withAnimation(Motion.spring) { selected = plan }
                }
                .appear(delay: 0.2 + Double(index) * Motion.stagger)
            }
        }
        .overlay(alignment: .top) {
            discountTag
                .offset(y: -12)
                .appear(delay: 0.4, animation: Motion.pop)
        }
    }

    private var discountTag: some View {
        HStack(spacing: 4) {
            KitIcon("gift", size: 14)
            Text("For you 50% OFF").font(.system(size: 12))
        }
        .foregroundStyle(PremiumPalette.discountText)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(PremiumPalette.discountFill, in: Capsule())
    }

    private var payButton: some View {
        Button(action: onPurchase) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "apple.logo").font(.system(size: 14))
                Text("Pay")
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(PremiumPalette.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

// MARK: - Plan card

private struct PremiumPlanCard: View {
    let plan: PremiumPlan
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(plan.title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(PremiumPalette.text)
                        .frame(height: 24)
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        ForEach(Array(plan.details.enumerated()), id: \.offset) { _, line in
                            Text(line)
                                .font(.system(size: 13))
                                .foregroundStyle(PremiumPalette.text.opacity(0.8))
                                .frame(height: 16)
                        }
                    }
                    HStack(spacing: Spacing.xs) {
                        Text(plan.price)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PremiumPalette.text.opacity(0.9))
                        if let original = plan.originalPrice {
                            Text(original)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(PremiumPalette.text.opacity(0.5))
                        }
                    }
                    .frame(height: 20)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                checkable
            }
            .padding(.leading, 20)
            .padding([.trailing, .vertical], Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PremiumPalette.elevated, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(PremiumPalette.border, lineWidth: 0.5)
            }
        }
        .buttonStyle(.pressable)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var checkable: some View {
        ZStack {
            Circle().fill(isSelected ? PremiumPalette.primary : PremiumPalette.page)
            Circle().strokeBorder(isSelected ? PremiumPalette.primary : PremiumPalette.border, lineWidth: 1)
            KitIcon("checkmark", size: 14)
                .foregroundStyle(Color.black)
                .scaleEffect(isSelected ? 1 : 0.2)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: 24, height: 24)
    }
}

#Preview("Get Premium") {
    GetPremiumView(onPurchase: {}, onClose: {})
}
