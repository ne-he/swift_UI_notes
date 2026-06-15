import Foundation

/// Abstraction over note persistence.
///
/// The view model depends on this protocol rather than a concrete store, which
/// lets tests inject an in-memory implementation and keeps the door open for
/// swapping `UserDefaults` out for files, a database, or the cloud later on.
public protocol NotesStore {
    /// Returns the persisted notes, or an empty array if none were saved.
    func load() -> [Note]

    /// Persists the full set of notes, replacing whatever was stored before.
    func save(_ notes: [Note])
}
