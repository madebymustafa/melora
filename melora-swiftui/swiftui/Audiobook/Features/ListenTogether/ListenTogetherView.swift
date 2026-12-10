import SwiftUI

/// Entry screen for shared listening: an intro state and a live session state.
///
/// The session drives the app's real `PlayerStore`, so play/pause here controls
/// the same audio as the full player.
struct ListenTogetherView: View {
    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player

    @State private var book: Book?
    @State private var listeners: [ListenFriend] = []
    @State private var options = SessionOptions()
    @State private var sheet: Sheet?
    @State private var detent: PresentationDetent = .height(340)
    @Environment(\.dismiss) private var dismiss

    private enum Sheet: Identifiable {
        case choose, invite, listeners
        var id: Self { self }
    }

    /// Name of the person being invited.
    var friendName = "Anna"
    /// Dismisses the whole screen when the book sheet is closed without a choice.
    var closesWhenCancelled = false

    var body: some View {
        Group {
            if let book {
                session(book)
            } else {
                PublicProfileView(user: FeedMock.enzo)
            }
        }
        .sheet(item: $sheet, onDismiss: { if book == nil && closesWhenCancelled { dismiss() } }) { sheetContent($0) }
        .onAppear { if book == nil && sheet == nil { sheet = .choose } }
    }

    // MARK: Session

    private func isCurrent(_ book: Book) -> Bool { player.book?.id == book.id }

    private func session(_ book: Book) -> some View {
        let playing = isCurrent(book) && player.isPlaying

        return VStack(spacing: Spacing.md) {
            Spacer(minLength: 0)
            VStack(spacing: Spacing.md) {
                BookCover(book: book, width: 256, cornerRadius: Radius.sm)
                    .appear(delay: 0.05, scale: 0.9, offset: 16)
                VStack(spacing: Spacing.xs) {
                    Text(book.title).appFont(.smMedium).foregroundStyle(Color.Theme.foreground)
                    Text(repo.author(book.authorId)?.name ?? "")
                        .appFont(.sm).foregroundStyle(Color.Theme.foreground(0.7))
                }
                listenersButton
            }
            Spacer(minLength: 0)
            VStack(spacing: Spacing.md) {
                HStack {
                    Text("Chapter 4").appFont(.lgMedium).foregroundStyle(Color.Theme.foreground)
                    Spacer()
                    KitIcon("list.bullet", size: 20).foregroundStyle(Color.Theme.foreground)
                }
                progress(book)
                controls(book, playing: playing)
            }
            .appear(delay: 0.15)
            HStack {
                KitIcon("airplayaudio", size: 18)
                Spacer()
                KitIcon("moon", size: 18)
            }
            .foregroundStyle(Color.Theme.foreground(0.6))
            .padding(.top, Spacing.xs)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.bottom, Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                ToolbarIconButton(systemImage: "chevron.down", action: leave)
                    .accessibilityLabel("Leave session")
            }
            ToolbarItem(placement: .principal) {
                Text(book.title).appFont(.lgMedium).foregroundStyle(Color.Theme.foreground)
            }
            ToolbarItem(placement: .topBarTrailing) { ToolbarIconButton(systemImage: "gift") {} }
            ToolbarItem(placement: .topBarTrailing) { ToolbarIconButton(systemImage: "square.and.arrow.up") {} }
        }
    }

    private var listenersButton: some View {
        Button { sheet = .listeners } label: {
            VStack(spacing: Spacing.xs) {
                HStack(spacing: -8) {
                    ForEach(listeners.prefix(4)) { ListenerAvatar(friend: $0, size: 32) }
                    Text("+99")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground)
                        .frame(width: 32, height: 32)
                        .background(Color.Theme.card, in: Circle())
                        .overlay { Circle().strokeBorder(Color.Theme.background, lineWidth: 2) }
                }
                Text("124 people are listening now")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Listeners")
    }

    private func progress(_ book: Book) -> some View {
        let fraction = isCurrent(book) ? player.progress : 0.4
        return VStack(spacing: Spacing.xs) {
            ProgressView(value: min(max(fraction, 0), 1))
                .tint(Color.Theme.foreground)
            HStack {
                Text(DurationFormat.clock(isCurrent(book) ? player.currentTime : 0))
                Spacer()
                Text(DurationFormat.clock(isCurrent(book) ? player.duration : Double(book.durationSeconds)))
            }
            .appFont(.xs)
            .monospacedDigit()
            .foregroundStyle(Color.Theme.foreground(0.7))
        }
    }

    private func controls(_ book: Book, playing: Bool) -> some View {
        HStack {
            KitIcon("arrow.down.circle", size: 24)
            Spacer()
            Button { player.skip(by: -15) } label: { KitIcon("gobackward.15", size: 28) }
            Spacer()
            Button { togglePlayback(book) } label: {
                KitIcon(playing ? "pause.fill" : "play.fill", size: 24)
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .frame(width: 56, height: 56)
                    .background(Color.Theme.primary, in: Circle())
            }
            .accessibilityLabel(playing ? "Pause" : "Play")
            Spacer()
            Button { player.skip(by: 15) } label: { KitIcon("goforward.15", size: 28) }
            Spacer()
            KitIcon("bookmark", size: 24)
        }
        .buttonStyle(.pressable)
        .foregroundStyle(Color.Theme.foreground)
    }

    // MARK: Sheets

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .choose:
            NavigationStack {
                ChooseBookForSessionView(friendName: friendName, onSearchFocus: { focused in
                    if focused { detent = .large }
                }, onStart: startSession)
            }
            .presentationDetents([.height(340), .large], selection: $detent)
            .presentationBackground(Color.Theme.elevated)
        case .invite:
            EmptyView()
        case .listeners:
            ListenersOptionsSheet(
                listeners: listeners,
                options: $options,
                onRemove: { friend in listeners.removeAll { $0.id == friend.id } },
                onLeave: leave
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: Actions

    private func startSession(_ book: Book, friends: [ListenFriend]) {
        withAnimation(Motion.spring) {
            self.book = book
            listeners = friends
            sheet = nil
        }
        if player.book?.id != book.id { player.play(book) }
    }

    private func leave() {
        player.pause()
        withAnimation(Motion.spring) {
            book = nil
            listeners = []
            sheet = nil
        }
        if closesWhenCancelled { dismiss() } else { sheet = .choose }
    }

    private func togglePlayback(_ book: Book) {
        if isCurrent(book) { player.togglePlayPause() } else { player.play(book) }
    }
}

#Preview {
    NavigationStack { ListenTogetherView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}
