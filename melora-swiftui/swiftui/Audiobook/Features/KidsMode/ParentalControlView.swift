import SwiftUI

/// Parental controls: set a four-digit PIN and a daily listening limit.
struct ParentalControlView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var pin = ""
    @State private var minutes = 20.0
    @FocusState private var pinFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.md) {
                    Text("Set PIN")
                        .appFont(.sm)
                        .foregroundStyle(Color.Theme.foreground(0.7))
                    HStack(spacing: Spacing.sm) {
                        ForEach(0..<4, id: \.self) { index in
                            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                                .fill(Color.Theme.cardInner)
                                .frame(width: 48, height: 48)
                                .overlay {
                                    Text(index < pin.count ? String(Array(pin)[index]) : "")
                                        .appFont(.lgMedium)
                                        .foregroundStyle(Color.Theme.foreground)
                                }
                        }
                    }
                    .overlay {
                        TextField("", text: $pin)
                            .keyboardType(.numberPad)
                            .focused($pinFocused)
                            .opacity(0.02)
                            .onChange(of: pin) { _, value in
                                pin = String(value.filter(\.isNumber).prefix(4))
                            }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { pinFocused = true }
                }

                Rectangle().fill(Color.Theme.border).frame(height: 0.5)

                VStack(spacing: Spacing.xs) {
                    HStack {
                        Text("Minutes per Day")
                            .appFont(.sm)
                            .foregroundStyle(Color.Theme.foreground(0.9))
                        Spacer()
                        Text("\(Int(minutes))min")
                            .appFont(.sm)
                            .foregroundStyle(Color.Theme.foreground(0.9))
                    }
                    Slider(value: $minutes, in: 5...180, step: 5)
                        .tint(Color.Theme.foreground)
                    HStack {
                        Text("🐌").font(.system(size: 14))
                        Spacer()
                        Text("🧠").font(.system(size: 14))
                    }
                }

                VStack(spacing: Spacing.sm) {
                    Button { dismiss() } label: {
                        Text("Done")
                            .appFont(.smMedium)
                            .foregroundStyle(Color.Theme.primaryForeground)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color.Theme.primary, in: Capsule())
                    }
                    .buttonStyle(.pressable)
                    Button("Cancel") { dismiss() }
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground)
                        .frame(height: 40)
                }
            }
            .padding(Spacing.md)
        }
        .background(Color.Theme.background)
        .navigationTitle("Parental Controls")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: Int(minutes))
    }
}

#Preview {
    NavigationStack { ParentalControlView() }
        .environment(MockRepository())
}
