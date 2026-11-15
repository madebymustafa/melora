import SwiftUI

/// Account tab root: profile header, premium banner and grouped navigation rows.
struct AccountView: View {
    var onOpenProfile: () -> Void = {}
    var onOpenGoals: () -> Void = {}
    var onOpenKidsMode: () -> Void = {}
    var onOpenLeaderboards: () -> Void = {}
    var onOpenOffline: () -> Void = {}
    var onOpenGift: () -> Void = {}
    var onOpenPremium: () -> Void = {}
    var onOpenReviews: () -> Void = {}
    var onOpenMessages: () -> Void = {}
    var onOpenPrivacy: () -> Void = {}
    var onOpenSupport: () -> Void = {}
    var onOpenTerms: () -> Void = {}
    var onSignOut: () -> Void = {}

    @Environment(MockRepository.self) private var repo
    @State private var confirmSignOut = false
    @State private var signOutTick = 0
    @State private var showFeedback = false

    private var user: UserProfile? { repo.user }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                AccountCard {
                    VStack(spacing: Spacing.lg) {
                        header.appear(delay: 0)
                        premiumBanner.appear(delay: Motion.stagger)
                        VStack(spacing: Spacing.xxs) {
                            group1.appear(delay: Motion.stagger * 2)
                            group2.appear(delay: Motion.stagger * 3)
                        }
                    }
                    .padding(Spacing.md)
                }
                .scrollTransition { content, phase in
                    content.opacity(phase.isIdentity ? 1 : 0.6)
                }

                Button { confirmSignOut = true } label: {
                    HStack(spacing: Spacing.xs) {
                        LucideIcon("log-out", size: 14)
                        Text("Log out").appFont(.smMedium)
                    }
                    .foregroundStyle(Color.Theme.foreground)
                    .padding(.horizontal, Spacing.lg)
                    .frame(height: 40)
                    .opacity(0.45)
                }
                .buttonStyle(.pressable)
                .appear(delay: Motion.stagger * 4)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .background(Color.Theme.background)
        .navigationTitle("Account")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                PremiumBadge(title: "Get 35%", action: onOpenGift)
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .confirmationDialog("Sign out of your account?", isPresented: $confirmSignOut, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) {
                signOutTick += 1
                onSignOut()
            }
            Button("Cancel", role: .cancel) {}
        }
        .sensoryFeedback(.warning, trigger: signOutTick)
        .sheet(isPresented: $showFeedback) {
            NavigationStack { FeedbackView() }
                .presentationDetents([.height(600), .large])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: Spacing.xs) {
            AccountAvatar(symbol: user?.avatarSymbol ?? "person.fill", imageName: user?.avatarImage, size: 44)
            VStack(spacing: Spacing.xxs) {
                HStack(spacing: Spacing.xxs) {
                    Text(user?.name ?? "Guest")
                        .appFont(.lgMedium)
                        .foregroundStyle(Color.Theme.foreground)
                    VerifiedBadge()
                }
                Text("Dostoevsky for depth, Gogol for grin.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.9))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: Premium banner

    private var premiumBanner: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        let isPremium = user?.isPremium == true
        let covers = ["book-ikigai", "book-dune", "book-the-lord-of-the-rings", "book-1984"].compactMap(repo.book)
        return ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Self.premiumPinkTop, Self.premiumPinkBottom],
                           startPoint: .top, endPoint: .bottom)

            coverGrid(covers)

            // Frosted lower band (from y = 74): a blurred copy of the covers under a light wash.
            ZStack(alignment: .topLeading) {
                Self.premiumPinkBottom
                coverGrid(covers).blur(radius: 9)
                Color.white.opacity(0.1)
            }
            .mask(alignment: .top) {
                VStack(spacing: 0) { Color.clear.frame(height: 74); Color.black }
            }
            .overlay(alignment: .top) {
                Rectangle().fill(.white.opacity(0.5)).frame(height: 0.5).offset(y: 74)
            }

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(isPremium ? "Premium Active" : "Get Premium Access")
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground)
                Text(isPremium ? "Thanks for supporting us." : "Listen without limits, anytime.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
            .padding(Spacing.md)

            Button(action: onOpenPremium) {
                HStack(spacing: Spacing.xs) {
                    LucideIcon(isPremium ? "settings" : "lock-open", size: 14)
                    Text(isPremium ? "Manage" : "Unlock").appFont(.smMedium)
                }
                .foregroundStyle(Color.Theme.primaryForeground)
                .padding(.horizontal, Spacing.md)
                .frame(height: 34)
                .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
            .padding(.leading, Spacing.md)
            .padding(.top, 92)
        }
        .frame(height: 142)
        .clipShape(shape)
        .accessibilityElement(children: .contain)
    }

    /// Four covers in two rows, tilted -30 degrees and peeking in from the top right.
    private func coverGrid(_ covers: [Book]) -> some View {
        let widths: [CGFloat] = [54, 60, 54, 60]
        return VStack(spacing: 8) {
            ForEach(0..<2, id: \.self) { row in
                HStack(spacing: 4.8) {
                    ForEach(0..<2, id: \.self) { col in
                        let i = row * 2 + col
                        if i < covers.count {
                            Image(covers[i].coverImage)
                                .resizable().scaledToFill()
                                .frame(width: widths[i], height: 72)
                                .clipShape(RoundedRectangle(cornerRadius: 3.6, style: .continuous))
                        }
                    }
                }
            }
        }
        .frame(width: 123.6)
        .rotationEffect(.degrees(-30))
        .position(x: 306, y: 67)
    }

    /// Premium banner gradient (P3): magenta in dark mode, soft pink in light mode.
    private static let premiumPinkTop = Color(p3Dark: (0.78, 0.1, 0.42), p3Light: (0.97, 0.66, 0.84))
    private static let premiumPinkBottom = Color(p3Dark: (0.72, 0.08, 0.4), p3Light: (0.96, 0.55, 0.77))

    // MARK: Row groups

    private var group1: some View {
        VStack(spacing: Spacing.xxs) {
            actionRow("user-round", "Profile", action: onOpenProfile)
            link("settings", "Account") { AccountDetailView() }
            actionRow("goal", "Listening Goals", action: onOpenGoals)
            actionRow("trophy", "Leaderboards", action: onOpenLeaderboards)
            actionRow("star", "My Reviews", action: onOpenReviews)
            actionRow("baby", "Kids Mode", action: onOpenKidsMode)
            actionRow("mail", "Messages", badge: 3, action: onOpenMessages)
            link("settings-2", "Preferences") { PreferencesView() }
            link("bell-ring", "Notifications") { NotificationSettingsView() }
        }
    }

    private var group2: some View {
        VStack(spacing: Spacing.xxs) {
            Rectangle()
                .fill(Color.Theme.border)
                .frame(height: 0.5)
                .padding(.leading, 36)
                .padding(.vertical, Spacing.sm)
            actionRow("shield", "Privacy", action: onOpenPrivacy)
            actionRow("life-buoy", "Support", action: onOpenSupport)
            Button { showFeedback = true } label: {
                AccountRowLabel(icon: "message-square-quote", title: "Send Feedback", showsChevron: false)
            }
            .buttonStyle(.pressable)
            actionRow("scroll-text", "Terms of Use", action: onOpenTerms)
        }
    }

    private func actionRow(_ icon: String, _ title: LocalizedStringKey, badge: Int? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            AccountRowLabel(icon: icon, title: title, badge: badge)
        }
        .buttonStyle(.pressable)
    }

    private func link<D: View>(_ icon: String, _ title: LocalizedStringKey, chevron: Bool = true, @ViewBuilder destination: @escaping () -> D) -> some View {
        NavigationLink(destination: destination) {
            AccountRowLabel(icon: icon, title: title, showsChevron: chevron)
        }
        .buttonStyle(.pressable)
    }
}

#Preview {
    NavigationStack { AccountView() }
        .environment(MockRepository())
}
