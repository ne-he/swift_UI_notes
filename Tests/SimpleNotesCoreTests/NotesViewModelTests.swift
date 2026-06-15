import XCTest
@testable import SimpleNotesCore

@MainActor
final class NotesViewModelTests: XCTestCase {

    // MARK: Helpers

    private func makeSUT(_ notes: [Note] = []) -> (sut: NotesViewModel, store: InMemoryNotesStore) {
        let store = InMemoryNotesStore(notes)
        return (NotesViewModel(store: store), store)
    }

    private func note(_ title: String, _ category: NoteCategory = .lainnya, createdAt: TimeInterval = 0) -> Note {
        Note(title: title, content: "", category: category,
             createdAt: Date(timeIntervalSince1970: createdAt),
             updatedAt: Date(timeIntervalSince1970: createdAt))
    }

    // MARK: Loading

    func test_init_loadsNotesFromStore() {
        let (sut, _) = makeSUT([note("A"), note("B")])
        XCTAssertEqual(sut.notes.count, 2)
        XCTAssertFalse(sut.isEmpty)
    }

    func test_init_emptyStore_startsEmpty() {
        let (sut, _) = makeSUT()
        XCTAssertTrue(sut.isEmpty)
        XCTAssertTrue(sut.displayedNotes.isEmpty)
    }

    // MARK: Add / update

    func test_addNote_insertsAtTopTrimmedAndPersists() {
        let (sut, store) = makeSUT()
        sut.addNote(title: "  Judul  ", content: "  isi  ", category: .pribadi)

        XCTAssertEqual(sut.notes.count, 1)
        XCTAssertEqual(sut.notes.first?.title, "Judul", "title should be trimmed")
        XCTAssertEqual(sut.notes.first?.content, "isi", "content should be trimmed")
        XCTAssertEqual(sut.notes.first?.category, .pribadi)
        XCTAssertEqual(store.load().count, 1, "should be persisted to the store")
    }

    func test_updateNote_changesFieldsAndMarksEdited() {
        let original = note("Lama")
        let (sut, _) = makeSUT([original])

        sut.updateNote(id: original.id, title: "Baru", content: "konten", category: .pekerjaan)

        let updated = sut.notes.first
        XCTAssertEqual(updated?.title, "Baru")
        XCTAssertEqual(updated?.content, "konten")
        XCTAssertEqual(updated?.category, .pekerjaan)
        XCTAssertTrue(updated?.wasEdited ?? false, "updatedAt should move past createdAt")
    }

    func test_updateNote_unknownID_isNoOp() {
        let (sut, _) = makeSUT([note("A")])
        sut.updateNote(id: UUID(), title: "x", content: "y", category: .ide)
        XCTAssertEqual(sut.notes.first?.title, "A")
    }

    // MARK: Search & filter

    func test_search_matchesTitleAndContentCaseInsensitively() {
        let (sut, _) = makeSUT([
            Note(title: "Belanja", content: "telur dan kopi"),
            Note(title: "Rapat", content: "produk")
        ])

        sut.searchText = "TELUR"
        XCTAssertEqual(sut.displayedNotes.map(\.title), ["Belanja"])

        sut.searchText = "rapat"
        XCTAssertEqual(sut.displayedNotes.map(\.title), ["Rapat"])

        sut.searchText = "   "
        XCTAssertEqual(sut.displayedNotes.count, 2, "whitespace-only query shows everything")
    }

    func test_categoryFilter_limitsAndCounts() {
        let (sut, _) = makeSUT([
            note("P1", .pribadi), note("P2", .pribadi), note("W1", .pekerjaan)
        ])

        sut.categoryFilter = .pribadi
        XCTAssertEqual(Set(sut.displayedNotes.map(\.title)), ["P1", "P2"])
        XCTAssertEqual(sut.count(for: .pribadi), 2)
        XCTAssertEqual(sut.count(for: .pekerjaan), 1)
        XCTAssertEqual(sut.count(for: nil), 3)
    }

    // MARK: Sorting & pinning

    func test_sort_newestOldestAndTitle() {
        let (sut, _) = makeSUT([
            note("Banana", createdAt: 10),
            note("Apple", createdAt: 20)
        ])

        sut.sortOption = .newest
        XCTAssertEqual(sut.displayedNotes.map(\.title), ["Apple", "Banana"])

        sut.sortOption = .oldest
        XCTAssertEqual(sut.displayedNotes.map(\.title), ["Banana", "Apple"])

        sut.sortOption = .titleAZ
        XCTAssertEqual(sut.displayedNotes.map(\.title), ["Apple", "Banana"])
    }

    func test_pinnedNotes_floatToTopRegardlessOfSort() {
        let (sut, _) = makeSUT([
            note("A", createdAt: 30),
            note("B", createdAt: 20),
            note("C", createdAt: 10)
        ])
        let oldest = sut.notes.first { $0.title == "C" }!

        sut.togglePin(oldest)

        XCTAssertEqual(sut.displayedNotes.first?.title, "C", "pinned note wins even though it is oldest")
        XCTAssertEqual(sut.displayedNotes.map(\.title), ["C", "A", "B"])
    }

    // MARK: Deletion (offset mapping is the tricky part)

    func test_deleteAtOffsets_mapsThroughDisplayedOrder() {
        // Displayed (newest first) = [New, Old]; deleting offset 0 must hit "New".
        let (sut, store) = makeSUT([
            note("Old", createdAt: 1),
            note("New", createdAt: 2)
        ])

        sut.delete(at: IndexSet(integer: 0))

        XCTAssertEqual(sut.notes.map(\.title), ["Old"])
        XCTAssertEqual(store.load().map(\.title), ["Old"], "persisted too")
    }

    func test_deleteAtOffsets_respectsActiveFilter() {
        let (sut, _) = makeSUT([
            note("Keep", .pribadi, createdAt: 1),
            note("Drop", .pekerjaan, createdAt: 2)
        ])
        sut.categoryFilter = .pekerjaan   // displayed = [Drop]

        sut.delete(at: IndexSet(integer: 0))

        XCTAssertEqual(sut.notes.map(\.title), ["Keep"], "only the visible (filtered) note is removed")
    }

    // MARK: Undo

    func test_deleteSingle_thenUndo_restores() {
        let (sut, _) = makeSUT([note("Keep"), note("Bye")])
        let bye = sut.notes.first { $0.title == "Bye" }!

        sut.delete(bye)
        XCTAssertFalse(sut.notes.contains { $0.title == "Bye" })
        XCTAssertTrue(sut.canUndoDelete)

        sut.undoLastDelete()
        XCTAssertTrue(sut.notes.contains { $0.title == "Bye" })
        XCTAssertFalse(sut.canUndoDelete, "undo buffer is cleared after restoring")
    }

    func test_deleteAll_thenUndo_restoresEverything() {
        let (sut, store) = makeSUT([note("1"), note("2"), note("3")])

        sut.deleteAll()
        XCTAssertTrue(sut.isEmpty)
        XCTAssertTrue(store.load().isEmpty)

        sut.undoLastDelete()
        XCTAssertEqual(sut.notes.count, 3)
        XCTAssertEqual(store.load().count, 3)
    }

    func test_loadSampleNotes_populatesAndPersists() {
        let (sut, store) = makeSUT()
        sut.loadSampleNotes()
        XCTAssertFalse(sut.isEmpty)
        XCTAssertEqual(store.load().count, sut.notes.count)
    }
}
