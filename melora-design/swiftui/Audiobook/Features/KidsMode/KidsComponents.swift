import SwiftUI

// MARK: - Models

/// A child profile created in Kids Mode (local only).
struct KidProfile: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var ageRange: KidAgeRange
}

enum KidAgeRange: String, CaseIterable, Identifiable {
    case toddler = "3–5"
    case kid = "6–8"
    case preteen = "9–12"

    var id: String { rawValue }
}

// MARK: - Avatar

/// Round kid avatar (the kit's 3D ghost picture).
struct KidAvatarView: View {
    var size: CGFloat = 64

    var body: some View {
        Image("kid-avatar-ghost")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
