import SwiftUI

/// Sheet to set a goal: a Period / Daily switch, then either a duration with a number of books
/// or a number of listening minutes per day.
struct SetPeriodGoalSheet: View {
    @Binding var books: Int
    @Binding var days: Int
    @Binding var minutes: Int
    var initialTab = 0
    @Environment(\.dismiss) private var dismiss

    @State private var tab = 0
    @State private var draftBooks: Double = 24
    @State private var draftDays = 365
    @State private var draftMinutes: Double = 30

    private let durations = [30, 90, 180, 365]

    var body: some View {
        VStack(spacing: Spacing.lg) {
            GoalSheetHeader(title: "Set Your Goal") { dismiss() }

            HStack {
                GoalSegmentedControl(options: ["Period", "Daily"], selection: $tab.animation(Motion.spring))
                    .frame(width: 160)
                Spacer()
            }

            if tab == 0 { periodForm } else { dailyForm }

            Spacer(minLength: 0)

            Button {
                books = Int(draftBooks)
                days = draftDays
                minutes = Int(draftMinutes)
                dismiss()
            } label: {
                Text("Confirm Goal")
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
        }
        .padding(Spacing.md)
        .background(Color.Theme.elevated)
        .presentationDetents([.height(500)])
        .presentationDragIndicator(.hidden)
        .onAppear {
            tab = initialTab
            draftBooks = Double(books)
            draftDays = days
            draftMinutes = Double(minutes)
        }
    }

    private var periodForm: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("Choose Duration")
                    .appFont(.sm)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                Picker("Duration", selection: $draftDays) {
                    ForEach(durations, id: \.self) { Text("\($0) Days").tag($0) }
                }
                .pickerStyle(.segmented)
                .controlSize(.large)
                .sensoryFeedback(.selection, trigger: draftDays)
            }
            sliderBlock(title: "Number of Books", value: $draftBooks, range: 1...100, step: 1) {
                HStack(spacing: Spacing.xs) {
                    LucideIcon("book-open", size: 16)
                    Text("\(Int(draftBooks)) Books")
                }
            }
        }
        .transition(.opacity)
    }

    private var dailyForm: some View {
        sliderBlock(title: "Minutes per Day", value: $draftMinutes, range: 5...240, step: 5) {
            HStack(spacing: Spacing.xs) {
                LucideIcon("clock", size: 16)
                Text(DurationFormat.short(Int(draftMinutes) * 60))
            }
        }
        .transition(.opacity)
    }

    private func sliderBlock<Bubble: View>(
        title: LocalizedStringKey,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double,
        @ViewBuilder bubble bubbleContent: () -> Bubble
    ) -> some View {
        let bubble = bubbleContent()
        let fraction = (value.wrappedValue - range.lowerBound) / (range.upperBound - range.lowerBound)
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .appFont(.sm)
                .foregroundStyle(Color.Theme.foreground(0.7))
            GeometryReader { proxy in
                bubble
                    .appFont(.smMedium)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.md)
                    .frame(height: 40)
                    .background(Color(hex: 0x3B2A7A), in: Capsule())
                    .overlay { Capsule().strokeBorder(.white.opacity(0.25), lineWidth: 0.5) }
                    .fixedSize()
                    .position(x: 16 + (proxy.size.width - 32) * fraction, y: 20)
            }
            .frame(height: 40)
            Slider(value: value, in: range, step: step)
                .tint(Color.Theme.foreground)
            HStack {
                Text("\u{1F40C}").font(.system(size: 16))
                Spacer()
                Text("\u{1F9E0}").font(.system(size: 16))
            }
        }
        .sensoryFeedback(.selection, trigger: Int(value.wrappedValue))
    }
}

#Preview {
    Color.Theme.background
        .sheet(isPresented: .constant(true)) {
            SetPeriodGoalSheet(books: .constant(90), days: .constant(365), minutes: .constant(30))
        }
        .environment(MockRepository())
}
