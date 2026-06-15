import Foundation
import Combine

/// Owns the note collection and every piece of list-shaping state:
/// search text, category filter and sort order.
///
/// The view model contains **no UI code** — it exposes plain published
/// properties and methods so it can be exercised in isolation by unit tests.
/// All mutations are funnelled through a single `persist()` call, keeping the
/// store and the in-memory array in lock-step.
///
/// Marked `@MainActor` because it backs SwiftUI views; all access happens on
/// the main thread.
@MainActor
public final class NotesViewModel: ObservableObject {

    /// The full, unfiltered set of notes. Mutated only through the methods below.
    @Published public private(set) var notes: [Note]

    /// Live search query applied to titles and bodies.
    @Published public var searchText: String = ""

    /// Active sort order for the displayed list.
    @Published public var sortOption: NoteSortOption = .newest

    /// Active category filter, or `nil` to show every category.
    @Published public var categoryFilter: NoteCategory?

    private let store: NotesStore

    /// Snapshot of the notes removed by the most recent delete, enabling undo.
    private var lastDeleted: [Note] = []

    public init(store: NotesStore) {
        self.store = store
        self.notes = store.load()
    }

    // MARK: - Derived data

    /// The notes to render: category-filtered, search-filtered, sorted, with
    /// pinned notes floated to the top.
    public var displayedNotes: [Note] {
        var result = notes

        if let category = categoryFilter {
            result = result.filter { $0.category == category }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(query) ||
                $0.content.localizedCaseInsensitiveContains(query)
            }
        }

        let comparator = Self.comparator(for: sortOption)
        result.sort { lhs, rhs in
            // Pinned notes always come first; ties fall back to the sort option.
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned }
            return comparator(lhs, rhs)
        }
        return result
    }

    /// `true` when there are no notes at all (ignores filters/search).
    public var isEmpty: Bool { notes.isEmpty }

    /// `true` when the last delete can still be undone.
    public var canUndoDelete: Bool { !lastDeleted.isEmpty }

    /// Count of notes in a category, or the total when `category` is `nil`.
    /// Drives the counts shown on the filter chips.
    public func count(for category: NoteCategory?) -> Int {
        guard let category else { return notes.count }
        return notes.lazy.filter { $0.category == category }.count
    }

    // MARK: - Mutations

    /// Creates a new note and inserts it at the top of the list.
    public func addNote(title: String, content: String, category: NoteCategory) {
        let note = Note(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category
        )
        notes.insert(note, at: 0)
        persist()
    }

    /// Updates an existing note's editable fields and bumps `updatedAt`.
    public func updateNote(id: UUID, title: String, content: String, category: NoteCategory) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[index].title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        notes[index].content = content.trimmingCharacters(in: .whitespacesAndNewlines)
        notes[index].category = category
        notes[index].updatedAt = Date()
        persist()
    }

    /// Toggles the pinned state of a note (does not count as an edit).
    public func togglePin(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        notes[index].isPinned.toggle()
        persist()
    }

    /// Deletes the notes at `offsets` **within `displayedNotes`** — i.e. the
    /// positions the List actually shows — mapping them back to storage by id.
    /// This is what keeps deletion correct while a filter or sort is active.
    public func delete(at offsets: IndexSet) {
        let shown = displayedNotes
        let ids = offsets.compactMap { shown.indices.contains($0) ? shown[$0].id : nil }
        deleteNotes(withIDs: Set(ids))
    }

    /// Deletes a single note by value.
    public func delete(_ note: Note) {
        deleteNotes(withIDs: [note.id])
    }

    /// Removes every note (recorded for undo).
    public func deleteAll() {
        guard !notes.isEmpty else { return }
        lastDeleted = notes
        notes.removeAll()
        persist()
    }

    /// Restores the notes removed by the most recent delete, skipping any that
    /// were re-created in the meantime.
    public func undoLastDelete() {
        guard !lastDeleted.isEmpty else { return }
        let existing = Set(notes.map(\.id))
        let restored = lastDeleted.filter { !existing.contains($0.id) }
        notes.insert(contentsOf: restored, at: 0)
        lastDeleted.removeAll()
        persist()
    }

    /// Replaces the current notes with a curated sample set (used on first
    /// launch and from the "Load sample" action).
    public func loadSampleNotes() {
        notes = Self.sampleNotes
        persist()
    }

    // MARK: - Private helpers

    private func deleteNotes(withIDs ids: Set<UUID>) {
        guard !ids.isEmpty else { return }
        lastDeleted = notes.filter { ids.contains($0.id) }
        notes.removeAll { ids.contains($0.id) }
        persist()
    }

    private func persist() {
        store.save(notes)
    }

    /// Returns a "strictly increasing" comparator for the given sort option.
    private static func comparator(for option: NoteSortOption) -> (Note, Note) -> Bool {
        switch option {
        case .newest:      return { $0.createdAt > $1.createdAt }
        case .oldest:      return { $0.createdAt < $1.createdAt }
        case .lastUpdated: return { $0.updatedAt > $1.updatedAt }
        case .titleAZ:     return { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }
}

// MARK: - Sample data

public extension NotesViewModel {

    /// A small, friendly set of starter notes for first launch and previews.
    static var sampleNotes: [Note] {
        let now = Date()
        return [
            Note(
                title: "Selamat datang di SimpleNotes 👋",
                content: "Ketuk tombol tulis untuk membuat catatan. Geser baris ke kiri untuk menyematkan, dan ke kanan untuk berbagi atau menghapus.",
                category: .lainnya,
                isPinned: true,
                createdAt: now.addingTimeInterval(-1_800),
                updatedAt: now.addingTimeInterval(-1_800)
            ),
            Note(
                title: "Belanja mingguan",
                content: "Kopi, telur, roti gandum, sayur, dan buah untuk seminggu.",
                category: .pribadi,
                createdAt: now.addingTimeInterval(-7_200),
                updatedAt: now.addingTimeInterval(-7_200)
            ),
            Note(
                title: "Rapat tim produk",
                content: "Bahas roadmap kuartal depan, demo fitur baru, dan follow-up desain.",
                category: .pekerjaan,
                createdAt: now.addingTimeInterval(-86_400),
                updatedAt: now.addingTimeInterval(-3_000)
            ),
            Note(
                title: "Ide aplikasi",
                content: "Habit tracker dengan streak harian dan pengingat yang adaptif.",
                category: .ide,
                createdAt: now.addingTimeInterval(-172_800),
                updatedAt: now.addingTimeInterval(-172_800)
            )
        ]
    }
}
