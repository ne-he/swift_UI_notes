import XCTest
@testable import SimpleNotesCore

final class NoteTests: XCTestCase {

    func test_wasEdited_isFalseWhenCreatedAndUpdatedCoincide() {
        let now = Date()
        let note = Note(title: "A", content: "", createdAt: now, updatedAt: now)
        XCTAssertFalse(note.wasEdited)
    }

    func test_wasEdited_isTrueAfterAMeaningfulEdit() {
        let now = Date()
        let note = Note(title: "A", content: "", createdAt: now, updatedAt: now.addingTimeInterval(60))
        XCTAssertTrue(note.wasEdited)
    }

    func test_wordCount_handlesEmptyAndExtraWhitespace() {
        XCTAssertEqual(Note(title: "t", content: "").wordCount, 0)
        XCTAssertEqual(Note(title: "t", content: "satu dua tiga").wordCount, 3)
        XCTAssertEqual(Note(title: "t", content: "  spasi   banyak  ").wordCount, 2)
        XCTAssertEqual(Note(title: "t", content: "baris\nbaru").wordCount, 2)
    }

    func test_codableRoundTrip_preservesEveryField() throws {
        let note = Note(title: "Judul", content: "Konten", category: .pekerjaan, isPinned: true)
        let data = try JSONEncoder().encode(note)
        let decoded = try JSONDecoder().decode(Note.self, from: data)
        XCTAssertEqual(decoded, note)
    }

    func test_category_hasSymbolForEveryCase() {
        for category in NoteCategory.allCases {
            XCTAssertFalse(category.symbolName.isEmpty)
            XCTAssertFalse(category.rawValue.isEmpty)
        }
    }
}
