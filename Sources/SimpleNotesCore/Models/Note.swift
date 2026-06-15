import Foundation

/// A single note created by the user.
///
/// `Note` is a value type so it is cheap to copy and trivial to test. It is
/// `Codable` for persistence and `Equatable`/`Hashable` so SwiftUI can diff
/// lists efficiently.
public struct Note: Identifiable, Codable, Equatable, Hashable {

    /// Stable identity, generated once when the note is created.
    public let id: UUID

    /// Short, human-readable title. Required (validated by the editor).
    public var title: String

    /// Free-form body text. May be empty.
    public var content: String

    /// The bucket this note belongs to.
    public var category: NoteCategory

    /// Whether the note is pinned to the top of the list.
    public var isPinned: Bool

    /// When the note was first created. Never changes.
    public let createdAt: Date

    /// When the note was last edited. Updated on every content change.
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        content: String,
        category: NoteCategory = .lainnya,
        isPinned: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.category = category
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public extension Note {

    /// `true` when the note has been edited meaningfully after creation.
    ///
    /// A one-second tolerance avoids flagging the note as "edited" just because
    /// `createdAt` and `updatedAt` were captured a few milliseconds apart.
    var wasEdited: Bool {
        updatedAt.timeIntervalSince(createdAt) > 1
    }

    /// Approximate number of words in `content`.
    var wordCount: Int {
        content.split { $0 == " " || $0.isNewline }.count
    }
}
