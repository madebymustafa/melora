import SwiftUI

/// Kids Mode entry: an empty state that leads to profile creation, then a list
/// of profiles with access to parental controls.
struct KidsModeView: View {
    @State private var profiles: [KidProfile] = []
    @State private var showCreate = false
    @State private var showParental = false

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()
            if profiles.isEmpty {
                emptyState
            } else {
                profileList
            }
        }
        .navigationTitle("Kids Mode")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showParental) {
            ParentalControlView()
        }
        .sheet(isPresented: $showCreate) {
            CreateKidProfileView { profile in
                withAnimation(Motion.spring) { profiles.append(profile) }
            }
        }
    }

    // MARK: Empty

    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            stackedCards
                .frame(height: 170)
                .appear()
            VStack(spacing: Spacing.xs) {
                Text("No profiles yet")
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foreground)
                Text("Set a PIN and create your child's profile to use Kids Mode.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .multilineTextAlignment(.center)
            }
            .appear(delay: 0.1)
            Spacer()
            PrimaryButton("Add Profile") { showCreate = true }
                .appear(delay: 0.2)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.bottom, Spacing.xs)
    }

    private var stackedCards: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .fill(Color.Theme.card)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                            .strokeBorder(Color.Theme.border, lineWidth: 0.5)
                    }
                    .frame(width: 260 - CGFloat(index) * 30, height: 64)
                    .offset(y: CGFloat(index - 2) * 30 + 30)
                    .opacity(1 - Double(index) * 0.25)
            }
            HStack(spacing: Spacing.sm) {
                LucideIcon("baby", size: 20)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Capsule().fill(Color.Theme.foreground(0.4)).frame(width: 90, height: 6)
                    Capsule().fill(Color.Theme.foreground(0.2)).frame(width: 140, height: 6)
                }
            }
            .padding(.horizontal, Spacing.md)
            .frame(width: 280, height: 72, alignment: .leading)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
        }
    }

    // MARK: Profiles

    private var profileList: some View {
        VStack(spacing: Spacing.md) {
            ScrollView {
                VStack(spacing: Spacing.sm) {
                    ForEach(Array(profiles.enumerated()), id: \.element.id) { index, profile in
                        HStack(spacing: Spacing.md) {
                            KidAvatarView(size: 56)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(profile.name)
                                    .appFont(.lgMedium)
                                    .foregroundStyle(Color.Theme.foreground)
                                Text("Ages \(profile.ageRange.rawValue)")
                                    .appFont(.sm)
                                    .foregroundStyle(Color.Theme.foregroundMuted)
                            }
                            Spacer()
                        }
                        .padding(Spacing.md)
                        .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                        .appear(delay: Double(index) * Motion.stagger)
                    }
                }
                .padding(.top, Spacing.md)
            }
            GlassButton("Parental Controls") { showParental = true }
            PrimaryButton("Add Profile") { showCreate = true }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.bottom, Spacing.xs)
    }
}

#Preview {
    NavigationStack { KidsModeView() }
        .environment(MockRepository())
}
