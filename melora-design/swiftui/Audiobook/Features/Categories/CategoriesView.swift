import SwiftUI

/// Grid of all book categories. Tapping a tile pushes `CategoryDetailView`.
struct CategoriesView: View {
    var onSelectBook: (Book) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                ForEach(Array(repo.categories.enumerated()), id: \.element.id) { index, category in
                    NavigationLink(value: category) {
                        CategoryTile(category: category, bookCount: repo.books(inCategory: category.id).count, index: index)
                    }
                    .buttonStyle(.pressable)
                    .appear(delay: min(Double(index) * 0.04, 0.4))
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.sm)
        }
        .background(Color.Theme.background)
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Category.self) { category in
            CategoryDetailView(category: category, onSelectBook: onSelectBook)
        }
    }
}

/// How a tile crops the shared pattern artwork exported from the design.
/// Values are fractions of the tile size; a negative size means the artwork is
/// rotated by 180 degrees, as in the design file.
private struct PatternSpec {
    let image: String
    let opacity: Double
    let width: CGFloat, height: CGFloat, left: CGFloat, top: CGFloat

    static let all: [PatternSpec] = [
        .init(image: "category-pattern-a", opacity: 0.2, width: 1.6396, height: 5.2723, left: -0.5333, top: -0.8108),
        .init(image: "category-pattern-a", opacity: 0.4, width: 1.4833, height: 5.1346, left: 0, top: -0.1731),
        .init(image: "category-pattern-a", opacity: 0.2, width: 1.7722, height: 5.0979, left: -0.1889, top: -1.5402),
        .init(image: "category-pattern-b", opacity: 0.2, width: 1.6396, height: 4.5416, left: -0.5333, top: -2.7339),
        .init(image: "category-pattern-b", opacity: 0.2, width: 1.6146, height: 4.3639, left: 0, top: -1.3255),
        .init(image: "category-pattern-b", opacity: 0.2, width: -1.2137, height: -3.9429, left: 1.0692, top: 3.2692),
        .init(image: "category-pattern-b", opacity: 0.2, width: 1.6146, height: 4.3639, left: -0.2849, top: -2.4019),
        .init(image: "category-pattern-b", opacity: 0.2, width: -1.2137, height: -3.9429, left: 1.1512, top: 2.47),
        .init(image: "category-pattern-b", opacity: 0.2, width: 1.6146, height: 4.3639, left: -0.607, top: -1.087),
        .init(image: "category-pattern-b", opacity: 0.2, width: -1.2137, height: -3.9429, left: 1.2013, top: 1.4674),
    ]
}

/// A single category card: elevated surface with decorative artwork and the name.
private struct CategoryTile: View {
    let category: Category
    let bookCount: Int
    let index: Int

    private var spec: PatternSpec { PatternSpec.all[index % PatternSpec.all.count] }

    var body: some View {
        Text(category.name)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.Theme.foreground(0.9))
            .lineLimit(1)
            .padding(.horizontal, Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 52)
            .background {
                GeometryReader { geo in
                    let spec = spec
                    let w = abs(spec.width) * geo.size.width
                    let h = abs(spec.height) * geo.size.height
                    let x = (spec.width < 0 ? spec.left + spec.width : spec.left) * geo.size.width
                    let y = (spec.height < 0 ? spec.top + spec.height : spec.top) * geo.size.height
                    Image(spec.image)
                        .resizable()
                        .frame(width: w, height: h)
                        .rotationEffect(.degrees(spec.width < 0 ? 180 : 0))
                        .offset(x: x, y: y)
                        .opacity(spec.opacity)
                }
                .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            }
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint("\(bookCount) books")
    }
}

#Preview {
    NavigationStack { CategoriesView() }
        .environment(MockRepository())
}
