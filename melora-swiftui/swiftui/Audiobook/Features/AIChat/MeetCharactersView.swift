import SwiftUI

/// "Meet the Characters": a two-column directory of the book's characters with a message composer.
struct MeetCharactersView: View {
    let book: Book

    @State private var selected: AIPersona?
    @State private var showTalk = false
    @State private var draft = ""
    @State private var pendingMessage: String?
    @FocusState private var focused: Bool

    private var characters: [AIPersona] { AIPersonaCatalog.characters(for: book) }
    private let columns = [GridItem(.flexible(), spacing: Spacing.md, alignment: .top),
                           GridItem(.flexible(), spacing: Spacing.md, alignment: .top)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                ForEach(Array(characters.enumerated()), id: \.element.id) { index, character in
                    Button { pendingMessage = nil; selected = character } label: { card(character) }
                        .buttonStyle(.pressable)
                        .appear(delay: Double(min(index, 5)) * Motion.stagger)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AIComposer(text: $draft, onSubmit: submit, onVoice: { showTalk = true }, focused: $focused)
                .padding(.top, Spacing.xs)
                .padding(.bottom, Spacing.xs)
        }
        .navigationBarTitleDisplayMode(.inline)
        .hidesTabBarAndMiniPlayer()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Text("Meet the Characters").appFont(.lgMedium).foregroundStyle(Color.Theme.foreground).fixedSize()
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(systemImage: "ellipsis") {}
                    .rotationEffect(.degrees(90))
                    .accessibilityLabel("More")
            }
        }
        .navigationDestination(item: $selected) { character in
            CharacterChatView(book: book, character: character, initialMessage: pendingMessage)
        }
        .navigationDestination(isPresented: $showTalk) {
            if let first = characters.first {
                AITalkView(book: book, session: AIChatSession(persona: first))
            }
        }
    }

    private func submit() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let first = characters.first else { return }
        pendingMessage = text
        draft = ""
        selected = first
    }

    private func card(_ character: AIPersona) -> some View {
        VStack(spacing: Spacing.xs) {
            AIPortrait(persona: character, size: 64)
            VStack(spacing: Spacing.xxs) {
                AIPersonaName(name: character.name)
                    .minimumScaleFactor(0.9)
                VStack(spacing: Spacing.xs) {
                    AIDetailItem(icon: "icon-map-pin", text: character.location)
                    AIDetailItem(icon: "icon-book-open", text: character.booksLabel)
                }
                AIStatTag(value: character.fans, label: "Fans")
                    .padding(.top, Spacing.xs)
            }
        }
        .padding(.horizontal, Spacing.xs)
        .padding(.bottom, Spacing.lg)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let book = repo.book("book-dune") {
            MeetCharactersView(book: book)
        }
    }
    .environment(repo)
}
