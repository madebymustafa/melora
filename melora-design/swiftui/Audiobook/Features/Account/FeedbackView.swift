import SwiftUI
import PhotosUI

/// Feedback sheet: category, message and optional screenshot, with a success state.
struct FeedbackView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var category: Category?
    @State private var mood: Int?
    @State private var message = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var screenshot: UIImage?
    @State private var isSent = false
    @FocusState private var editing: Bool

    private enum Category: String, CaseIterable, Identifiable {
        case idea, bug, content, audio, other
        var id: String { rawValue }
        var title: LocalizedStringKey {
            switch self {
            case .idea: "Idea"
            case .bug: "Bug"
            case .content: "Content"
            case .audio: "Audio"
            case .other: "Other"
            }
        }
    }

    private var canSend: Bool { mood != nil || !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()
            if isSent {
                successState.transition(.scale(scale: 0.9).combined(with: .opacity))
            } else {
                form.transition(.opacity)
            }
        }
        .navigationTitle("Help us improve")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(systemImage: "xmark") { dismiss() }
            }
        }
        .animation(Motion.spring, value: isSent)
        .sensoryFeedback(.success, trigger: isSent) { _, new in new }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    withAnimation(Motion.spring) { screenshot = UIImage(data: data) }
                }
            }
        }
    }

    // MARK: Form

    private var form: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.md) {
                    Text(mood.map { Self.moods[$0].emoji } ?? "\u{1F4AC}")
                        .font(.system(size: 56))
                        .frame(width: 96, height: 96)
                        .glassEffect(.regular.tint(Color.Theme.success.opacity(0.25)), in: Circle())
                        .contentTransition(.interpolate)
                        .id(mood)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                    Text("How was your experience?")
                        .appFont(.lgMedium)
                        .foregroundStyle(Color.Theme.foreground)
                    Text("Share your thoughts, ideas, or issues, we'd love to hear from you.")
                        .appFont(.base)
                        .foregroundStyle(Color.Theme.foreground(0.7))
                        .multilineTextAlignment(.center)
                    moodPicker
                }
                .padding(.top, Spacing.xs)
                .appear(delay: 0)

                VStack(spacing: Spacing.sm) {
                    categoryField
                    editor
                    attachment
                }
                .appear(delay: Motion.stagger)

                Button {
                    editing = false
                    isSent = true
                } label: {
                    Text("Send")
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.primaryForeground)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.Theme.primary, in: Capsule())
                        .opacity(canSend ? 1 : 0.5)
                }
                .buttonStyle(.pressable)
                .disabled(!canSend)
                .appear(delay: Motion.stagger * 2)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private static let moods: [(emoji: String, label: LocalizedStringKey)] = [
        ("\u{1F621}", "Terrible"), ("\u{1F615}", "Bad"), ("\u{1F610}", "Okay"),
        ("\u{1F642}", "Good"), ("\u{1F60D}", "Love it")
    ]

    private var moodPicker: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(Self.moods.indices, id: \.self) { index in
                let selected = mood == index
                Button {
                    withAnimation(Motion.spring) { mood = index }
                } label: {
                    VStack(spacing: 4) {
                        Text(Self.moods[index].emoji)
                            .font(.system(size: 30))
                            .scaleEffect(selected ? 1.18 : 1)
                            .grayscale(mood == nil || selected ? 0 : 0.8)
                            .opacity(mood == nil || selected ? 1 : 0.55)
                        Text(Self.moods[index].label)
                            .appFont(.xs)
                            .foregroundStyle(selected ? Color.Theme.foreground : Color.Theme.foreground(0.6))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xs)
                    .background(selected ? Color.Theme.cardInner : .clear, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(Self.moods[index].label)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: mood)
    }

    private var categoryField: some View {
        Menu {
            Picker("Category", selection: $category) {
                ForEach(Category.allCases) { Text($0.title).tag(Optional($0)) }
            }
        } label: {
            HStack {
                if let category {
                    Text(category.title).foregroundStyle(Color.Theme.foreground)
                } else {
                    Text("Category").foregroundStyle(Color.Theme.foreground(0.7))
                }
                Spacer()
                LucideIcon("chevron-down", size: 16).foregroundStyle(Color.Theme.foreground(0.7))
            }
            .appFont(.sm)
            .padding(.horizontal, Spacing.md)
            .frame(height: 40)
            .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
        .sensoryFeedback(.selection, trigger: category)
    }

    private var editor: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $message)
                .appFont(.sm)
                .foregroundStyle(Color.Theme.foreground)
                .scrollContentBackground(.hidden)
                .focused($editing)
                .padding(.horizontal, Spacing.sm - 5)
                .padding(.vertical, Spacing.xs)
            if message.isEmpty {
                Text("Type your feedback here...")
                    .appFont(.sm)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.sm + 1)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: 100)
        .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .strokeBorder(editing ? Color.Theme.foreground(0.4) : .clear, lineWidth: 0.5)
        }
        .animation(.easeOut(duration: 0.2), value: editing)
    }

    private var attachment: some View {
        PhotosPicker(selection: $photoItem, matching: .screenshots) {
            AttachmentLabel(screenshot: screenshot)
        }
        .buttonStyle(.pressable)
    }

    // MARK: Success

    private var successState: some View {
        VStack(spacing: Spacing.md) {
            Spacer()
            LucideIcon("check", size: 40)
                .foregroundStyle(.white)
                .frame(width: 96, height: 96)
                .background(Color(p3Dark: (0.05, 0.45, 0.31), p3Light: (0.0, 0.62, 0.42)), in: Circle())
                .overlay { Circle().strokeBorder(Color.Theme.success.opacity(0.9), lineWidth: 2) }
                .appear(animation: Motion.pop)
            Text("Thank you!")
                .appFont(.title)
                .foregroundStyle(Color.Theme.foreground)
                .appear(delay: Motion.stagger)
            Text("Your feedback helps us make the app better.")
                .appFont(.base)
                .foregroundStyle(Color.Theme.foregroundMuted)
                .multilineTextAlignment(.center)
                .appear(delay: Motion.stagger * 2)
            Spacer()
            PrimaryButton("Done") { dismiss() }
                .appear(delay: Motion.stagger * 3)
        }
        .padding(Spacing.md)
    }
}

#Preview {
    NavigationStack { FeedbackView() }
        .environment(MockRepository())
}

/// Dashed "screenshot upload" label with an optional thumbnail.
private struct AttachmentLabel: View {
    let screenshot: UIImage?

    var body: some View {
        HStack(spacing: Spacing.xs) {
            if let screenshot {
                Image(uiImage: screenshot)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 28, height: 28)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
            } else {
                LucideIcon("upload", size: 16)
            }
            Text("Screenshot upload")
        }
        .appFont(.sm)
        .foregroundStyle(Color.Theme.foreground(0.9))
        .frame(maxWidth: .infinity, minHeight: 44)
        .overlay {
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .strokeBorder(Color.Theme.border, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        }
    }
}
