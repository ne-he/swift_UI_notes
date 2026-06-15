import Foundation

/// Persists notes as a JSON blob inside `UserDefaults`.
///
/// `UserDefaults` is the right tool for a small, single-user note list: it is
/// synchronous, reliable, and requires no setup. The store is injectable
/// (custom suite + key) so tests never pollute the standard defaults.
public final class UserDefaultsNotesStore: NotesStore {

    private let defaults: UserDefaults
    private let key: String

    public init(defaults: UserDefaults = .standard, key: String = "simplenotes.notes.v1") {
        self.defaults = defaults
        self.key = key
    }

    public func load() -> [Note] {
        guard let data = defaults.data(forKey: key) else { return [] }
        do {
            return try JSONDecoder().decode([Note].self, from: data)
        } catch {
            // Corrupt or incompatible data: start clean rather than crash.
            return []
        }
    }

    public func save(_ notes: [Note]) {
        do {
            let data = try JSONEncoder().encode(notes)
            defaults.set(data, forKey: key)
        } catch {
            // Encoding an array of value-type, Codable notes effectively never
            // fails; we swallow the error so the UI stays responsive if it does.
        }
    }
}
