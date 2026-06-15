import Foundation

/// A non-persistent store that keeps notes in memory.
///
/// Used by unit tests (fast, isolated, no side effects) and by SwiftUI previews
/// that want predictable sample data.
public final class InMemoryNotesStore: NotesStore {

    private var storage: [Note]

    public init(_ initial: [Note] = []) {
        self.storage = initial
    }

    public func load() -> [Note] { storage }

    public func save(_ notes: [Note]) { storage = notes }
}
