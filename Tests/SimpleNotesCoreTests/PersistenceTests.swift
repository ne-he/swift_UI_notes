import XCTest
@testable import SimpleNotesCore

final class UserDefaultsNotesStoreTests: XCTestCase {

    /// A throwaway, isolated `UserDefaults` suite so tests never touch the
    /// standard defaults or each other.
    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    }

    func test_load_returnsEmptyWhenNothingSaved() {
        let store = UserDefaultsNotesStore(defaults: makeDefaults(), key: "k")
        XCTAssertTrue(store.load().isEmpty)
    }

    func test_saveThenLoad_roundTripsExactly() {
        let store = UserDefaultsNotesStore(defaults: makeDefaults(), key: "k")
        let notes = [
            Note(title: "A", content: "isi a", category: .pribadi, isPinned: true),
            Note(title: "B", content: "isi b", category: .ide)
        ]

        store.save(notes)

        XCTAssertEqual(store.load(), notes)
    }

    func test_save_overwritesPrevious() {
        let store = UserDefaultsNotesStore(defaults: makeDefaults(), key: "k")
        store.save([Note(title: "first", content: "")])
        store.save([Note(title: "second", content: "")])
        XCTAssertEqual(store.load().map(\.title), ["second"])
    }

    func test_load_corruptData_returnsEmptyInsteadOfCrashing() {
        let defaults = makeDefaults()
        defaults.set(Data("not json".utf8), forKey: "k")
        let store = UserDefaultsNotesStore(defaults: defaults, key: "k")
        XCTAssertTrue(store.load().isEmpty)
    }
}

final class InMemoryNotesStoreTests: XCTestCase {

    func test_initialNotesAreLoaded() {
        let store = InMemoryNotesStore([Note(title: "seed", content: "")])
        XCTAssertEqual(store.load().map(\.title), ["seed"])
    }

    func test_saveOverwrites() {
        let store = InMemoryNotesStore([Note(title: "old", content: "")])
        store.save([Note(title: "new", content: "")])
        XCTAssertEqual(store.load().map(\.title), ["new"])
    }
}
