import SwiftUI

/// Shown when the story ends: a shareable summary card rendered to an image.
struct WrappedShareSheet: View {
    let stats: WrappedStats
    var onReplay: () -> Void
    var onClose: () -> Void

    @State private var rendered: Image?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.lg) {
                WrappedShareCard(stats: stats)
                    .frame(width: 220)
                    .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
                    .rotationEffect(.degrees(-2))
                    .appear(delay: 0.05, scale: 0.85)

                VStack(spacing: Spacing.xxs) {
                    Text("That\u{2019}s a wrap!")
                        .appFont(.title2)
                        .foregroundStyle(Color.Theme.foreground)
                    Text("Share your \(String(stats.year)) listening story with friends.")
                        .appFont(.base)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                        .multilineTextAlignment(.center)
                }
                .appear(delay: 0.15)

                VStack(spacing: Spacing.sm) {
                    if let rendered {
                        ShareLink(item: rendered, subject: Text("My \(String(stats.year)) Wrapped"),
                                  message: Text(stats.shareText),
                                  preview: SharePreview("My \(String(stats.year)) Wrapped", image: rendered)) {
                            shareLabel
                        }
                        .buttonStyle(.pressable)
                    } else {
                        ShareLink(item: stats.shareText) { shareLabel }.buttonStyle(.pressable)
                    }
                    Button(action: onReplay) {
                        Text("Watch again")
                            .appFont(.smMedium)
                            .foregroundStyle(Color.Theme.foreground)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                    }
                    .buttonStyle(.pressable)
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
                .appear(delay: 0.25)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.sm)
            .frame(maxHeight: .infinity, alignment: .top)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onClose) { KitIcon("xmark", size: 17) }
                        .accessibilityLabel("Close")
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
        .task { render() }
    }

    private var shareLabel: some View {
        HStack(spacing: Spacing.xs) {
            KitIcon("square.and.arrow.up", size: 16)
            Text("Share").appFont(.smMedium)
        }
        .foregroundStyle(Color.Theme.primaryForeground)
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .background(Color.Theme.primary, in: Capsule())
    }

    private func render() {
        let renderer = ImageRenderer(content: WrappedShareCard(stats: stats).frame(width: 360))
        renderer.scale = displayScale
        if let image = renderer.uiImage { rendered = Image(uiImage: image) }
    }
}

/// The story-sized summary card (intro slide palette).
struct WrappedShareCard: View {
    let stats: WrappedStats
    private var palette: WrappedSlide.Palette { WrappedSlide.intro.palette }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(String(stats.year))
                .font(.system(size: 56, weight: .heavy))
                .foregroundStyle(palette.accent)
            Text("wrapped")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(palette.accent)
                .padding(.bottom, Spacing.md)

            HStack(spacing: -18) {
                ForEach(Array(WrappedContent.covers.prefix(4).enumerated()), id: \.offset) { index, cover in
                    Color.clear
                        .aspectRatio(0.73, contentMode: .fit)
                        .overlay { Image(cover).resizable().scaledToFill() }
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        .rotationEffect(.degrees(Double(index - 2) * 5 + 2))
                        .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                }
            }
            .padding(.bottom, Spacing.md)

            stat("\(stats.hours)", "hours listened")
            stat("\(stats.completedCount)", "books completed")
            stat(stats.topCategoryName, "top genre")
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aspectRatio(9 / 16, contentMode: .fit)
        .background(palette.background)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func stat(_ value: String, _ label: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text(value).font(.system(size: 22, weight: .bold)).foregroundStyle(palette.ink)
            Text(label).font(.system(size: 14)).foregroundStyle(palette.ink.opacity(0.75))
        }
        .padding(.vertical, 2)
    }
}
