import SwiftUI

/// Gift sheet: a short pitch, what the recipient gets and a share-link button.
struct GiftView: View {
    var book: Book?

    @Environment(\.dismiss) private var dismiss

    private var shareText: String {
        if let book {
            return "I'm gifting you \"\(book.title)\". Join through my link and get a free trial with exclusive perks."
        }
        return "Join through my link and get a free trial with exclusive perks."
    }

    private static let perks: [(icon: String, tint: Color, text: LocalizedStringKey)] = [
        ("books.vertical.fill", Color(p3Dark: (0.45, 0.55, 1.0), p3Light: (0.3, 0.42, 0.95)), "7 days of unlimited listening for free"),
        ("percent", Color(p3Dark: (0.2, 0.8, 0.5), p3Light: (0.05, 0.65, 0.4)), "Continue with 10% off their first month"),
        ("headphones", Color(p3Dark: (1.0, 0.45, 0.4), p3Light: (0.92, 0.32, 0.3)), "Instant access to thousands of audiobooks"),
        ("bubble.left.and.bubble.right.fill", Color(p3Dark: (0.75, 0.45, 1.0), p3Light: (0.6, 0.32, 0.92)), "Join you in discussing this book together")
    ]

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    GlassIconButton(systemImage: "xmark") { dismiss() }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.xs)

                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        BrandBadge(size: 100)
                            .padding(.top, Spacing.lg)
                            .appear(delay: 0)

                        VStack(spacing: Spacing.xs) {
                            Text("Gift a Story, Share the Experience")
                                .appFont(.xlSemibold)
                                .foregroundStyle(Color.Theme.foreground)
                                .multilineTextAlignment(.center)
                            Text("Send this book to a friend, they\u{2019}ll get a free trial and exclusive perks just for joining through your link.")
                                .appFont(.base)
                                .foregroundStyle(Color.Theme.foreground(0.7))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, Spacing.xs)
                        .appear(delay: Motion.stagger)

                        perks.appear(delay: Motion.stagger * 2)
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.bottom, Spacing.lg)
                }
                .scrollBounceBehavior(.basedOnSize)

                ShareLink(item: shareText) {
                    HStack(spacing: Spacing.xs) {
                        Text("Send Link").appFont(.smMedium)
                        LucideIcon("send", size: 16)
                    }
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.Theme.primary, in: Capsule())
                }
                .buttonStyle(.pressable)
                .padding(.horizontal, Spacing.md)
                .padding(.bottom, Spacing.xs)
            }
        }
    }

    private var perks: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("What They\u{2019}ll Get?")
                .appFont(.lgMedium)
                .foregroundStyle(Color.Theme.foreground)
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ForEach(Array(Self.perks.enumerated()), id: \.offset) { _, perk in
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: perk.icon)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(perk.tint)
                            .frame(width: 22)
                        Text(perk.text)
                            .appFont(.sm)
                            .foregroundStyle(Color.Theme.foreground(0.9))
                    }
                }
            }
            Rectangle().fill(Color.Theme.border).frame(height: 0.5)
            Text("No credit card required to start. After the free trial, subscription continues at $4.49/month (10% discount applied).")
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }
}

#Preview {
    GiftView(book: nil)
        .environment(MockRepository())
}
