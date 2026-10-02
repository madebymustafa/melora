import SwiftUI

/// Round close button used in the sheet headers.
private struct ExploreSheetCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image("icon-close").renderingMode(.template).resizable()
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.Theme.foreground)
                .frame(width: 40, height: 40)
                .background(Color.Theme.muted, in: Circle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Close")
    }
}

/// Centered title with a trailing close button.
private struct ExploreSheetHeader: View {
    let title: LocalizedStringKey
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .appFont(.baseMedium)
                .foregroundStyle(Color.Theme.foreground)
            HStack {
                Spacer()
                ExploreSheetCloseButton(action: onClose)
            }
        }
        .frame(height: 40)
    }
}

/// Filter sheet for book results. Edits a draft and applies it on confirm.
struct ExploreFilterSheet: View {
    @Binding var filter: ExploreFilter

    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ExploreFilter()

    private var languages: [String] { Array(Set(repo.books.map(\.language))).sorted() }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            ExploreSheetHeader(title: "Filter") { dismiss() }
            VStack(spacing: Spacing.lg) {
                menuField(title: "Category", value: repo.category(draft.categoryId ?? "")?.name) {
                    Button("Any") { draft.categoryId = nil }
                    ForEach(repo.categories) { category in
                        Button(category.name) { draft.categoryId = category.id }
                    }
                }
                menuField(title: "Language", value: draft.language) {
                    Button("Any") { draft.language = nil }
                    ForEach(languages, id: \.self) { language in
                        Button(language) { draft.language = language }
                    }
                }
                Picker("", selection: $draft.format) {
                    ForEach(ExploreFormat.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .controlSize(.large)
                .labelsHidden()
                .frame(width: 237, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                lengthSection
                VStack(spacing: Spacing.xs) {
                    toggleRow("Friends are Reading", isOn: $draft.friendsReading)
                    toggleRow("Most Listened", isOn: $draft.mostListened)
                }
            }
            Spacer(minLength: 0)
            ExplorePillButton(title: "Filter", height: 48, fillsWidth: true) {
                filter = draft
                dismiss()
            }
        }
        .padding(Spacing.md)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.Theme.elevated)
        .onAppear { draft = filter }
        .sensoryFeedback(.selection, trigger: draft)
    }

    private func menuField<Items: View>(title: LocalizedStringKey, value: String?, @ViewBuilder items: () -> Items) -> some View {
        Menu {
            items()
        } label: {
            HStack {
                if let value {
                    Text(value).foregroundStyle(Color.Theme.foreground)
                } else {
                    Text(title).foregroundStyle(Color.Theme.foregroundMuted)
                }
                Spacer()
                Image("icon-chevron-down").renderingMode(.template).resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foregroundMuted)
            }
            .appFont(.base)
            .padding(.horizontal, Spacing.sm)
            .frame(height: 40)
            .background(Color.Theme.background, in: RoundedRectangle(cornerRadius: Radius.lg - 4, style: .continuous))
        }
    }

    private var lengthSection: some View {
        VStack(spacing: Spacing.lg) {
            HStack {
                Text("Length")
                Spacer()
                Text(lengthLabel)
            }
            .appFont(.sm)
            .foregroundStyle(Color.Theme.foreground)
            RangeSlider(range: $draft.lengthHours, bounds: ExploreFilter.lengthBounds)
        }
    }

    private var lengthLabel: String {
        let upper = draft.lengthHours.upperBound
        let top = upper >= ExploreFilter.lengthBounds.upperBound ? "\(Int(upper))+" : "\(Int(upper))"
        return "\(Int(draft.lengthHours.lowerBound)) - \(top) hour"
    }

    private func toggleRow(_ title: LocalizedStringKey, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .appFont(.sm)
            .foregroundStyle(Color.Theme.foreground)
            .tint(Color.Theme.primary)
            .frame(height: 36)
    }
}

/// Two-thumb slider for a closed range, snapped to whole units.
private struct RangeSlider: View {
    @Binding var range: ClosedRange<Double>
    let bounds: ClosedRange<Double>

    private let thumb: CGFloat = 24

    var body: some View {
        GeometryReader { proxy in
            let track = proxy.size.width - thumb
            let span = bounds.upperBound - bounds.lowerBound
            let lowX = (range.lowerBound - bounds.lowerBound) / span * track
            let highX = (range.upperBound - bounds.lowerBound) / span * track

            ZStack(alignment: .leading) {
                Capsule().fill(Color.Theme.muted).frame(height: 4)
                Capsule().fill(Color.Theme.primary)
                    .frame(width: max(highX - lowX, 0), height: 4)
                    .offset(x: lowX + thumb / 2)
                handle.offset(x: lowX)
                    .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                        let v = valueFor(x: value.location.x - thumb / 2 + lowX, track: track, span: span)
                        range = min(v, range.upperBound - 1)...range.upperBound
                    })
                handle.offset(x: highX)
                    .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                        let v = valueFor(x: value.location.x - thumb / 2 + highX, track: track, span: span)
                        range = range.lowerBound...max(v, range.lowerBound + 1)
                    })
            }
            .frame(height: thumb)
        }
        .frame(height: thumb)
    }

    private var handle: some View {
        Circle()
            .fill(Color.Theme.primary)
            .frame(width: thumb, height: thumb)
            .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
    }

    private func valueFor(x: Double, track: Double, span: Double) -> Double {
        let raw = bounds.lowerBound + min(max(x / track, 0), 1) * span
        return min(max(raw.rounded(), bounds.lowerBound), bounds.upperBound)
    }
}

/// Sort sheet with a single-selection radio list.
struct ExploreSortSheet: View {
    @Binding var sort: ExploreSort

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Spacing.lg) {
            ExploreSheetHeader(title: "Sort by") { dismiss() }
            VStack(spacing: 0) {
                ForEach(ExploreSort.allCases) { option in
                    let isSelected = option == sort
                    Button {
                        withAnimation(Motion.spring) { sort = option }
                        Task {
                            try? await Task.sleep(for: .milliseconds(250))
                            dismiss()
                        }
                    } label: {
                        HStack(spacing: Spacing.sm) {
                            radio(isSelected)
                            Text(option.title)
                                .appFont(.sm)
                                .foregroundStyle(Color.Theme.foreground)
                            Spacer()
                        }
                        .frame(height: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.pressable)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.Theme.elevated)
        .sensoryFeedback(.selection, trigger: sort)
    }

    private func radio(_ isSelected: Bool) -> some View {
        Circle()
            .fill(isSelected ? Color.Theme.primary : Color.Theme.background)
            .overlay { Circle().strokeBorder(Color.Theme.border, lineWidth: isSelected ? 0 : 0.5) }
            .frame(width: 24, height: 24)
            .overlay {
                if isSelected {
                    Image("icon-check").renderingMode(.template).resizable()
                        .frame(width: 14, height: 14)
                        .foregroundStyle(Color.Theme.primaryForeground)
                }
            }
    }
}
