import CarPlay
import Observation
import UIKit

/// Builds and updates every CarPlay template.
///
/// CarPlay calls the project handlers on the main thread, so this type lives on
/// the main actor together with `PlayerStore` and `MockRepository`.
final class CarPlayTemplates {
    private let interfaceController: CPInterfaceController
    private let repository: MockRepository
    private let player: PlayerStore

    /// List items that show the "now playing" indicator, keyed by book id.
    private var bookItems: [(bookId: String, item: CPListItem)] = []
    private var isObserving = false

    /// Rates the playback-rate button cycles through.
    private static let rates: [Float] = [1.0, 1.25, 1.5, 2.0, 0.75]

    init(interfaceController: CPInterfaceController, repository: MockRepository, player: PlayerStore) {
        self.interfaceController = interfaceController
        self.repository = repository
        self.player = player
        configureNowPlaying()
    }

    // MARK: Root

    func makeRoot() -> CPTabBarTemplate {
        let tabs = CPTabBarTemplate(templates: [makeHome(), makeLibrary(), makeBrowse()])
        isObserving = true
        observePlayer()
        return tabs
    }

    func stopObserving() { isObserving = false }

    // MARK: Home

    private func makeHome() -> CPListTemplate {
        var sections: [CPListSection] = []

        // Keep Listening: books with saved progress, plus the current book.
        var keepIds = Array((repository.user?.progress ?? [:]).keys).sorted()
        if let current = player.book?.id {
            keepIds.removeAll { $0 == current }
            keepIds.insert(current, at: 0)
        }
        let keep = keepIds.compactMap(repository.book)
        if !keep.isEmpty {
            sections.append(CPListSection(items: keep.map { listItem(for: $0, showsProgress: true) },
                                          header: "Keep Listening", sectionIndexTitle: nil))
        }

        // Featured shelves as horizontal cover rows.
        let shelfIds = ["book-of-week", "trending", "just-for-you", "editors-pick"]
        let rows: [CPListTemplateItem] = shelfIds.compactMap { id in
            guard let shelf = repository.shelves.first(where: { $0.id == id }) else { return nil }
            return imageRow(title: shelf.title, books: repository.books(in: shelf))
        }
        if !rows.isEmpty {
            sections.append(CPListSection(items: rows, header: "Featured", sectionIndexTitle: nil))
        }

        let template = CPListTemplate(title: "Home", sections: sections)
        template.tabTitle = "Home"
        template.tabImage = UIImage(systemName: "house.fill")
        return template
    }

    // MARK: Library

    private func makeLibrary() -> CPListTemplate {
        let progress = repository.user?.progress ?? [:]
        let inProgress = repository.books.filter { progress[$0.id] != nil }
        let notStarted = repository.books.filter { progress[$0.id] == nil }

        var sections: [CPListSection] = []
        if !inProgress.isEmpty {
            sections.append(CPListSection(items: inProgress.map { listItem(for: $0, showsProgress: true) },
                                          header: "In Progress", sectionIndexTitle: nil))
        }
        if !notStarted.isEmpty {
            sections.append(CPListSection(items: notStarted.map { listItem(for: $0, showsProgress: false) },
                                          header: "Not Started", sectionIndexTitle: nil))
        }

        let template = CPListTemplate(title: "Library", sections: sections)
        template.tabTitle = "Library"
        template.tabImage = UIImage(systemName: "books.vertical.fill")
        return template
    }

    // MARK: Browse

    private func makeBrowse() -> CPListTemplate {
        let items = repository.categories.map { category in
            let count = repository.books(inCategory: category.id).count
            let item = CPListItem(
                text: category.name,
                detailText: count == 1 ? "1 book" : "\(count) books",
                image: UIImage(systemName: category.symbol)?
                    .withTintColor(UIColor(category.accent), renderingMode: .alwaysOriginal)
            )
            item.accessoryType = .disclosureIndicator
            item.handler = { [weak self] _, completion in
                self?.showCategory(category)
                completion()
            }
            return item
        }
        let template = CPListTemplate(title: "Browse", sections: [CPListSection(items: items)])
        template.tabTitle = "Browse"
        template.tabImage = UIImage(systemName: "square.grid.2x2.fill")
        return template
    }

    private func showCategory(_ category: Category) {
        let books = repository.books(inCategory: category.id)
        let template = CPListTemplate(
            title: category.name,
            sections: [CPListSection(items: books.map { listItem(for: $0, showsProgress: false) })]
        )
        template.emptyViewTitleVariants = ["No books yet"]
        interfaceController.pushTemplate(template, animated: true, completion: nil)
    }

    // MARK: Items

    private func listItem(for book: Book, showsProgress: Bool) -> CPListItem {
        let item = CPListItem(text: book.title, detailText: detail(for: book),
                              image: cover(book, size: CPListItem.maximumImageSize))
        if showsProgress, let listened = repository.user?.progress[book.id], book.durationSeconds > 0 {
            item.playbackProgress = min(1, CGFloat(listened) / CGFloat(book.durationSeconds))
        }
        item.isPlaying = player.book?.id == book.id && player.isPlaying
        item.playingIndicatorLocation = .trailing
        item.handler = { [weak self] _, completion in
            self?.play(book)
            completion()
        }
        bookItems.append((book.id, item))
        return item
    }

    private func imageRow(title: String, books: [Book]) -> CPListImageRowItem {
        let size = CPListImageRowItemRowElement.maximumImageSize
        let elements = books.map { book in
            CPListImageRowItemRowElement(image: cover(book, size: size) ?? UIImage(), title: book.title,
                                         subtitle: repository.author(book.authorId)?.name)
        }
        let row = CPListImageRowItem(text: title, elements: elements, allowsMultipleLines: false)
        row.listImageRowHandler = { [weak self] _, index, completion in
            if books.indices.contains(index) { self?.play(books[index]) }
            completion()
        }
        row.handler = { [weak self] _, completion in
            if let first = books.first { self?.play(first) }
            completion()
        }
        return row
    }

    private func detail(for book: Book) -> String {
        let author = repository.author(book.authorId)?.name ?? ""
        let hours = book.durationSeconds / 3600, minutes = (book.durationSeconds % 3600) / 60
        let length = hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
        return author.isEmpty ? length : "\(author) · \(length)"
    }

    /// The asset-catalog cover, scaled for the car screen with rounded corners.
    private func cover(_ book: Book, size: CGSize) -> UIImage? {
        guard let source = UIImage(named: book.coverImage) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = max(interfaceController.carTraitCollection.displayScale, 2)
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            let rect = CGRect(origin: .zero, size: size)
            UIBezierPath(roundedRect: rect, cornerRadius: min(size.width, size.height) * 0.08).addClip()
            // Aspect fill.
            let scale = max(size.width / source.size.width, size.height / source.size.height)
            let drawn = CGSize(width: source.size.width * scale, height: source.size.height * scale)
            source.draw(in: CGRect(x: (size.width - drawn.width) / 2, y: (size.height - drawn.height) / 2,
                                   width: drawn.width, height: drawn.height))
        }
    }

    // MARK: Playback

    private func play(_ book: Book) {
        player.play(book)
        showNowPlaying()
    }

    private func showNowPlaying() {
        let nowPlaying = CPNowPlayingTemplate.shared
        guard interfaceController.topTemplate !== nowPlaying else { return }
        interfaceController.pushTemplate(nowPlaying, animated: true, completion: nil)
    }

    // MARK: Now Playing

    private func configureNowPlaying() {
        let nowPlaying = CPNowPlayingTemplate.shared
        nowPlaying.isAlbumArtistButtonEnabled = false
        nowPlaying.isUpNextButtonEnabled = false

        let chapters = CPNowPlayingImageButton(image: UIImage(systemName: "list.bullet")!) { [weak self] _ in
            self?.showChapters()
        }
        let rate = CPNowPlayingPlaybackRateButton { [weak self] _ in
            self?.cycleRate()
        }
        nowPlaying.updateNowPlayingButtons([rate, chapters])
    }

    private func cycleRate() {
        let rates = Self.rates
        let index = rates.firstIndex(of: player.rate) ?? 0
        player.rate = rates[(index + 1) % rates.count]
    }

    private func showChapters() {
        guard let book = player.book else { return }
        let items = book.chapters.enumerated().map { index, chapter in
            let item = CPListItem(text: chapter.title, detailText: Self.time(chapter.durationSeconds))
            item.isPlaying = index == player.chapterIndex
            item.playingIndicatorLocation = .trailing
            item.handler = { [weak self] _, completion in
                self?.player.selectChapter(index)
                self?.interfaceController.popTemplate(animated: true, completion: nil)
                completion()
            }
            return item
        }
        let template = CPListTemplate(title: "Chapters", sections: [CPListSection(items: items)])
        interfaceController.pushTemplate(template, animated: true, completion: nil)
    }

    private static func time(_ seconds: Int) -> String {
        let h = seconds / 3600, m = (seconds % 3600) / 60, s = seconds % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }

    // MARK: Observation

    /// Keeps the "now playing" bars on list items in sync with the shared player,
    /// whether playback was started from the car or from the phone.
    private func observePlayer() {
        guard isObserving else { return }
        withObservationTracking {
            let playingId = player.isPlaying ? player.book?.id : nil
            for entry in bookItems { entry.item.isPlaying = entry.bookId == playingId }
        } onChange: { [weak self] in
            Task { @MainActor in self?.observePlayer() }
        }
    }
}
