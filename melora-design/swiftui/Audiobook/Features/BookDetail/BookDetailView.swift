import SwiftUI

/// Book detail: cover on a softly blurred backdrop, key facts, description,
/// tags, character chat teaser, reviews and recommendations. A floating
/// action bar above the tab bar starts playback.
struct BookDetailView: View {
    let book: Book

    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @Environment(\.router) private var router
    @State private var expanded = false
    @State private var reviewed = false
    @State private var showReview = false
    @State private var likedReviews: Set<String> = []
    @State private var savedReviews: Set<String> = []
    @State private var showMenu = false
    @State private var scrollY: CGFloat = 0

    private var author: Author? { repo.author(book.authorId) }
    private var narrator: Narrator? { repo.narrator(book.narratorId) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                cover
                info.appear(delay: 0.1)
                facts.appear(delay: 0.15)
                description.appear(delay: 0.2)
                tags.appear(delay: 0.25)
                divider
                characters.appear(delay: 0.3)
                divider
                reviews.appear(delay: 0.35)
                similar.appear(delay: 0.4)
            }
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, new in
            scrollY = new
        }
        .background(alignment: .top) { backdrop }
        .background(Color.Theme.background)
        .navigationBarBackButtonHidden()
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar { toolbarContent }
        .safeAreaInset(edge: .bottom, spacing: 0) { listenBar }
        .sheet(isPresented: $showMenu) { BookDetailMenuSheet(book: book) }
        .fullScreenCover(isPresented: $showReview) {
            WriteReviewFlowView(book: book, onSubmit: { _ in reviewed = true }, onFinish: { showReview = false })
        }
    }

    // MARK: Hero

    /// Blurred cover art behind the top of the page. It extends under the
    /// status bar, grows with overscroll and fades out long before the facts
    /// card, so no edge is ever visible.
    private var backdrop: some View {
        let stretch = max(0, -scrollY)
        let height = 760 + stretch
        return Image(book.coverImage)
            .resizable()
            .scaledToFill()
            .frame(width: 704, height: height)
            .blur(radius: 7)
            .opacity(0.3)
            .frame(maxWidth: .infinity, alignment: .top)
            .frame(height: height, alignment: .top)
            .clipped()
            .mask(
                LinearGradient(stops: [
                    .init(color: .black, location: 0),
                    .init(color: .black, location: (300 + stretch) / height),
                    .init(color: .clear, location: (620 + stretch) / height)
                ], startPoint: .top, endPoint: .bottom)
            )
            .offset(y: -83 - max(0, scrollY))
            .frame(maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
    }

    /// The cover shrinks and fades a little as the page scrolls up.
    private var cover: some View {
        let progress = min(max(scrollY / 320, 0), 1)
        return BookCover(book: book, width: 256, cornerRadius: Radius.sm)
            .tiltEffect(cornerRadius: Radius.sm)
            .frame(width: 256, height: 256)
            .shadow(color: .black.opacity(0.33), radius: 27, y: 34)
            .scaleEffect(1 - 0.45 * progress, anchor: .bottom)
            .opacity(1 - 0.5 * progress)
            .frame(maxWidth: .infinity)
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(book.title)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.Theme.foreground)
                .frame(minHeight: 28, alignment: .leading)
            Text(author?.name ?? "")
                .font(.system(size: 12))
                .foregroundStyle(Color.Theme.foreground(0.6))
                .frame(minHeight: 16, alignment: .leading)
                .onTapGesture { if let author { router?.push(author) } }
            Button { router?.push(AppRoute.reviews(book)) } label: {
                HStack(spacing: 4) {
                    KitIcon("star.fill", size: 12)
                    Text("\(book.rating, format: .number.precision(.fractionLength(1))) (\(book.ratingCount, format: .number.notation(.compactName)))")
                        .font(.system(size: 12))
                    KitIcon("chevron.right", size: 12)
                }
                .foregroundStyle(Color.Theme.foreground(0.7))
                .padding(.top, Spacing.xs)
            }
            .buttonStyle(.pressable)
        }
        .padding(.horizontal, Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var divider: some View {
        Rectangle().fill(Color.Theme.border).frame(height: 0.5)
    }

    // MARK: Sections

    private var facts: some View {
        Grid(alignment: .topLeading, horizontalSpacing: Spacing.lg, verticalSpacing: Spacing.lg) {
            GridRow {
                fact("clock", "Duration", DurationFormat.short(book.durationSeconds))
                fact("globe", "Language", book.language)
            }
            GridRow {
                fact("calendar", "Released", String(book.releaseYear))
                fact("mic", "Narrator", narrator?.name ?? "")
                    .onTapGesture { if let narrator { router?.push(narrator) } }
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(Color.Theme.border, lineWidth: 0.5))
        .padding(.horizontal, Spacing.md)
    }

    private func fact(_ symbol: String, _ title: LocalizedStringKey, _ value: String) -> some View {
        HStack(alignment: .top, spacing: Spacing.xs) {
            KitIcon(symbol, size: 16).foregroundStyle(Color.Theme.foreground(0.8))
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.system(size: 12)).foregroundStyle(Color.Theme.foreground(0.6))
                Text(value).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.Theme.foreground(0.8)).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var description: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Book Description")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.Theme.foreground(0.8))
            Text(book.synopsis)
                .font(.system(size: 13))
                .foregroundStyle(Color.Theme.foreground(0.7))
                .lineLimit(expanded ? nil : 5)
            Button(expanded ? "See less" : "See more") {
                withAnimation(Motion.spring) { expanded.toggle() }
            }
            .font(.system(size: 12))
            .foregroundStyle(Color.Theme.foreground)
            .buttonStyle(.pressable)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.md)
    }

    private var tags: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.sm) {
                ForEach(book.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground)
                        .padding(.horizontal, Spacing.xs)
                        .padding(.vertical, Spacing.xxs)
                        .background(Color(dark: 0x26292D, light: 0xF5F5F5), in: Capsule())
                        .overlay(Capsule().strokeBorder(Color.Theme.border, lineWidth: 1))
                }
            }
            .padding(.horizontal, Spacing.md)
        }
        .scrollIndicators(.hidden)
    }

    /// Photo portraits for the character row. Dune has dedicated character
    /// portraits; every other book gets five distinct people photos chosen
    /// deterministically from its id, so a book always shows the same faces.
    /// The characters shown in the avatar row; each avatar opens that character's chat.
    private var characterPersonas: [AIPersona] { Array(AIPersonaCatalog.characters(for: book).prefix(6)) }

    /// Section title with a trailing chevron: "Rating & reviews  ›".
    private func sectionTitle(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(minHeight: 28)
                Spacer(minLength: 0)
                KitIcon("chevron.right", size: 20)
            }
            .foregroundStyle(Color.Theme.foreground)
            .padding(.horizontal, Spacing.md)
        }
        .buttonStyle(.pressable)
    }

    private var characters: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Button { router?.push(AppRoute.characters(book)) } label: {
                HStack(spacing: Spacing.xs) {
                    Text("Chat with Characters")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(minHeight: 28)
                    HStack(spacing: Spacing.xxs) {
                        Image("icon-sparkles").renderingMode(.template).resizable().frame(width: 14, height: 14)
                        Text("AI").font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(Color(dark: 0xFFFFFF, light: 0x4C1D95))
                    .padding(.horizontal, Spacing.xs).padding(.vertical, Spacing.xxs)
                    .background(Color(dark: 0x5B3FD0, light: 0xEDE9FE), in: Capsule())
                    .overlay(Capsule().strokeBorder(Color(dark: 0x7B61E8, light: 0xDDD6FE), lineWidth: 1))
                    Spacer(minLength: 0)
                    KitIcon("chevron.right", size: 20)
                }
                .foregroundStyle(Color.Theme.foreground)
                .padding(.horizontal, Spacing.md)
            }
            .buttonStyle(.pressable)

            ScrollView(.horizontal) {
                HStack(spacing: Spacing.md) {
                    ForEach(characterPersonas) { characterAvatar($0) }
                }
                .padding(.horizontal, Spacing.md)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: Spacing.xs) {
                Button { router?.push(AppRoute.characters(book)) } label: {
                    HStack(spacing: Spacing.xs) {
                        Image("icon-messages-square").renderingMode(.template).resizable().frame(width: 14, height: 14)
                        Text("Talk to a Character").font(.system(size: 13, weight: .medium))
                    }
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .padding(.horizontal, 20)
                    .frame(height: 40)
                    .background(Color.Theme.primary, in: Capsule())
                }
                .buttonStyle(.pressable)
                Text("Chat with iconic characters, brought to life by AI.")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
            .padding(.top, Spacing.md)
            .frame(maxWidth: .infinity)
        }
    }

    private func characterAvatar(_ persona: AIPersona) -> some View {
        Button { router?.push(AppRoute.characterChat(book, persona)) } label: {
            Image(persona.avatarImage ?? AIPersona.portrait(for: book.id, index: 0)).resizable().scaledToFill()
                .frame(width: 64, height: 64)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.Theme.background, lineWidth: 2))
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Chat with \(persona.name)")
    }

    private var reviews: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionTitle("Rating & reviews") { router?.push(AppRoute.reviews(book)) }
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Spacing.md) {
                    ForEach(repo.reviews(for: book.id)) { review in
                        reviewCard(review)
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func reviewCard(_ review: Review) -> some View {
        let tint = Color.Theme.foreground(0.6)
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            HStack(spacing: Spacing.sm) {
                ReviewAvatar(name: review.userName, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 2) {
                        ForEach(0..<review.rating, id: \.self) { _ in
                            KitIcon("star.fill", size: 12)
                        }
                    }
                    .foregroundStyle(Color.Theme.foreground)
                    HStack(spacing: Spacing.xxs) {
                        Text(review.userName).font(.system(size: 14, weight: .medium))
                        ZStack {
                            Image("icon-badge-check").renderingMode(.template).resizable()
                            Image("icon-badge-check-mark").renderingMode(.template).resizable()
                                .foregroundStyle(Color.Theme.primaryForeground)
                        }
                        .frame(width: 18, height: 18)
                    }
                    .foregroundStyle(Color.Theme.foreground)
                }
            }
            VStack(alignment: .leading, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: 16) {
                    Text(review.text)
                    if !review.tags.isEmpty {
                        Text(review.tags.map { "#\($0)" }.joined(separator: " ")).fontWeight(.medium)
                    }
                }
                .font(.system(size: 13))
                .foregroundStyle(Color.Theme.foreground(0.8))
                .padding(.top, Spacing.xs).padding(.leading, Spacing.xs)

                let liked = likedReviews.contains(review.id)
                let saved = savedReviews.contains(review.id)
                HStack(spacing: Spacing.xxs) {
                    reviewAction("icon-message-circle", review.comments) { router?.push(AppRoute.reviews(book)) }
                    reviewAction(liked ? "icon-heart-filled" : "icon-heart-small", review.likes + (liked ? 1 : 0),
                                 tint: liked ? Color.Theme.destructive : nil) {
                        withAnimation(Motion.spring) { likedReviews.formSymmetricDifference([review.id]) }
                    }
                    .sensoryFeedback(.impact(weight: .light), trigger: liked)
                    reviewAction(saved ? "icon-bookmark-filled" : "icon-bookmark-small", review.likes / 6 + (saved ? 1 : 0)) {
                        withAnimation(Motion.spring) { savedReviews.formSymmetricDifference([review.id]) }
                    }
                    ShareLink(item: "\u{201C}\(review.text)\u{201D} — \(review.userName) on \(book.title)") {
                        Image("icon-share-small").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    }
                    .accessibilityLabel("Share review")
                }
                .foregroundStyle(tint)
                .padding(.leading, Spacing.xs)
            }
            .padding(.leading, 36)
        }
        .padding(Spacing.md)
        .frame(width: 330, alignment: .leading)
        .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
    }

    private func reviewAction(_ icon: String, _ count: Int, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.xxs) {
                Image(icon).renderingMode(.template).resizable().frame(width: 16, height: 16)
                Text("\(count)").font(.system(size: 11, weight: .medium))
                    .contentTransition(.numericText())
                    .monospacedDigit()
            }
            .foregroundStyle(tint ?? Color.Theme.foreground(0.6))
        }
        .buttonStyle(.pressable)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var similar: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionTitle("You May Also Like") {}
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Spacing.md) {
                    ForEach(repo.books.filter { $0.id != book.id }) { other in
                        NavigationLink(value: other) {
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                BookCover(book: other, width: 158)
                                VStack(alignment: .leading, spacing: Spacing.xxs) {
                                    Text(other.title).font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(Color.Theme.foreground)
                                    Text(repo.author(other.authorId)?.name ?? "")
                                        .font(.system(size: 12)).foregroundStyle(Color.Theme.foreground(0.6))
                                }
                                .lineLimit(1)
                            }
                            .frame(width: 158, alignment: .leading)
                        }
                        .buttonStyle(.pressable)
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: Toolbar & action bar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            ToolbarIconButton(systemImage: "chevron.left") { dismiss() }
        }
        ToolbarItem(placement: .topBarTrailing) {
            ShareLink(item: book.title) {
                KitIcon("square.and.arrow.up", size: 20).foregroundStyle(Color.Theme.foreground)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button { showMenu = true } label: {
                Image("icon-ellipsis-vertical").renderingMode(.template).resizable()
                    .frame(width: 20, height: 20).foregroundStyle(Color.Theme.foreground)
            }
        }
    }

    private var listenBar: some View {
        let isCurrent = player.book?.id == book.id
        return ZStack {
            Button {
                if !isCurrent { player.play(book) } else { player.resume() }
                player.isExpanded = true
            } label: {
                HStack(spacing: Spacing.xs) {
                    Image(isCurrent && player.isPlaying ? "icon-pause-solid" : "icon-play-solid")
                        .renderingMode(.template).resizable().frame(width: 16, height: 16)
                    Text(isCurrent && player.isPlaying ? "Now Playing" : "Listen").font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(Color.Theme.primaryForeground)
                .padding(.horizontal, 28)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)

            // Write a review; shows a check once one was submitted.
            Button {
                showReview = true
            } label: {
                if reviewed {
                    KitIcon("checkmark", size: 16)
                } else {
                    Image("icon-feather-plus").renderingMode(.template).resizable().frame(width: 16, height: 16)
                }
            }
            .buttonStyle(.pressable)
            .foregroundStyle(Color.Theme.primaryForeground)
            .frame(width: 48, height: 48)
            .background(Color.Theme.primary, in: Circle())
            .sensoryFeedback(.success, trigger: reviewed)
            .accessibilityLabel(reviewed ? "Review submitted" : "Write a review")
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.md)
        .appear(delay: 0.3)
    }
}

#Preview {
    let repo = MockRepository()
    return NavigationStack { BookDetailView(book: repo.books[1]) }
        .environment(repo)
        .environment(PlayerStore())
}
