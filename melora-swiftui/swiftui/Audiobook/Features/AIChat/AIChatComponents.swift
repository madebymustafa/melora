import PhotosUI
import SwiftUI

// MARK: - Pink accent

extension Color {
    /// Rose used for the reader's own chat bubbles.
    static let aiBubble = Color(hex: 0xF43F5E)
    /// Pink used by the voice screen's microphone button and its ring.
    static let aiMic = Color(p3Dark: (0.86, 0.15, 0.47), p3Light: (0.86, 0.15, 0.47))
    static let aiMicRing = Color(p3Dark: (0.62, 0.09, 0.30), p3Light: (0.98, 0.81, 0.91))
}

// MARK: - Stat tag

/// "11k Fans" pill: a muted number followed by a bright label.
struct AIStatTag: View {
    let value: Int
    let label: LocalizedStringKey

    /// "11k", "5.2k", "892".
    static func compact(_ value: Int) -> String {
        guard value >= 1000 else { return "\(value)" }
        let thousands = Double(value) / 1000
        let text = thousands.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(thousands)) : String(format: "%.1f", locale: Locale(identifier: "en_US"), thousands)
        return text + "k"
    }

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            Text(Self.compact(value))
                .foregroundStyle(Color.Theme.foreground(0.45))
            Text(label)
                .foregroundStyle(Color.Theme.foreground)
        }
        .appFont(.xsMedium)
        .padding(.horizontal, Spacing.xs).padding(.vertical, Spacing.xxs)
        .background(Color.Theme.card, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.Theme.border, lineWidth: 0.5))
    }
}

/// Icon + caption pair used for a persona's location and book count.
struct AIDetailItem: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            Image(icon).renderingMode(.template).resizable().frame(width: 12, height: 12)
            Text(text).appFont(.xs).lineLimit(1)
        }
        .foregroundStyle(Color.Theme.foreground(0.7))
    }
}

/// Persona name with the verified badge.
struct AIPersonaName: View {
    let name: String
    var font: AppFont = .lgMedium

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            Text(name).appFont(font).lineLimit(1)
            FeedVerifiedBadge()
        }
        .foregroundStyle(Color.Theme.foreground)
    }
}

// MARK: - Portrait

/// Circular photo portrait, with a neutral symbol fallback.
struct AIPortrait: View {
    let persona: AIPersona
    var size: CGFloat = 64

    var body: some View {
        Avatar(image: persona.avatarImage, symbol: persona.avatarSymbol, size: size, seed: persona.id)
    }
}

// MARK: - Composer

/// "+", camera, message field and voice buttons shared by the chat screens.
/// "+" opens the photo library and the camera button takes a photo (the
/// library is used instead where no camera exists, such as the Simulator).
struct AIComposer: View {
    @Binding var text: String
    var onSubmit: () -> Void
    var onVoice: () -> Void
    var onPhoto: (Data) -> Void = { _ in }
    @FocusState.Binding var focused: Bool

    @State private var pickerItem: PhotosPickerItem?
    @State private var showLibrary = false
    @State private var showCamera = false

    var body: some View {
        HStack(spacing: Spacing.xs) {
            AICircleButton(icon: "icon-plus", label: "Add photo") { focused = false; showLibrary = true }
            AICircleButton(icon: "icon-camera", label: "Camera") {
                focused = false
                if UIImagePickerController.isSourceTypeAvailable(.camera) { showCamera = true } else { showLibrary = true }
            }
            TextField("", text: $text, prompt: Text("Message...").foregroundStyle(Color.Theme.foregroundMuted))
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground)
                .focused($focused)
                .submitLabel(.send)
                .onSubmit(onSubmit)
                .padding(.horizontal, Spacing.md + Spacing.xxs)
                .frame(height: 48)
                .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            AICircleButton(icon: "icon-audio-lines", label: "Voice mode", action: onVoice)
        }
        .padding(.horizontal, Spacing.md)
        .photosPicker(isPresented: $showLibrary, selection: $pickerItem, matching: .images)
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { image in
                if let data = image.jpegData(compressionQuality: 0.8) { onPhoto(data) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) { onPhoto(data) }
                pickerItem = nil
            }
        }
    }
}

/// System camera wrapped for SwiftUI.
private struct CameraPicker: UIViewControllerRepresentable {
    var onCapture: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onCapture(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

/// 48pt elevated circle holding a 16pt kit icon.
struct AICircleButton: View {
    let icon: String
    let label: LocalizedStringKey
    var fill: Color = Color.Theme.elevated
    var iconColor: Color = Color.Theme.foreground(0.7)
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(icon).renderingMode(.template).resizable()
                .frame(width: 16, height: 16)
                .foregroundStyle(iconColor)
                .frame(width: 48, height: 48)
                .background(fill, in: Circle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(label)
    }
}

// MARK: - Bubbles

/// Small pill separating days in a conversation.
struct AIDaySeparator: View {
    let text: String

    var body: some View {
        Text(text)
            .appFont(.xs)
            .foregroundStyle(Color.Theme.foregroundMuted)
            .padding(.horizontal, Spacing.xs).padding(.vertical, Spacing.xxs)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
    }
}

/// A chat bubble. Assistant bubbles carry the portrait when they end a group of replies.
struct AIChatBubble: View {
    let message: AIChatMessage
    let persona: AIPersona
    var showsAvatar = false

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            if isUser {
                Spacer(minLength: 56)
            } else {
                Group {
                    if showsAvatar { AIPortrait(persona: persona, size: 28) } else { Color.clear }
                }
                .frame(width: 28, height: 28)
            }
            bubble
            if !isUser { Spacer(minLength: 56) }
        }
        .frame(maxWidth: .infinity, alignment: isUser ? .trailing : .leading)
    }

    private var bubble: some View {
        Group {
            if message.isStreaming && message.text.isEmpty {
                AITypingIndicator()
            } else if let data = message.imageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 200, height: 200 * min(max(image.size.height / max(image.size.width, 1), 0.6), 1.4))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, -Spacing.md + 4).padding(.vertical, -Spacing.sm + 4)
                    .accessibilityLabel("Photo")
            } else {
                Text(message.text)
                    .appFont(.base)
                    .foregroundStyle(isUser ? Color.white : Color.Theme.foreground)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(.horizontal, Spacing.md).padding(.vertical, Spacing.sm)
        .background(
            isUser ? Color.aiBubble : Color.Theme.elevated,
            in: UnevenRoundedRectangle(
                topLeadingRadius: 20, bottomLeadingRadius: showsAvatar ? 4 : 20,
                bottomTrailingRadius: 20, topTrailingRadius: 20, style: .continuous)
        )
    }
}

/// Three bouncing dots.
struct AITypingIndicator: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate * 5
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color.Theme.foregroundMuted)
                        .frame(width: 7, height: 7)
                        .offset(y: reduceMotion ? 0 : -CGFloat(max(0, sin(t - Double(i) * 0.7))) * 4)
                }
            }
        }
        .frame(height: 20)
        .accessibilityLabel("Typing")
    }
}
