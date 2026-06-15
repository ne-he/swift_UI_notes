import Foundation

/// The category a note belongs to.
///
/// The raw value doubles as the user-facing label, and `symbolName` exposes an
/// SF Symbol that the UI layer can render. Colour mapping deliberately lives in
/// the UI layer (`NoteCategory+UI`) so this core type stays free of SwiftUI.
public enum NoteCategory: String, Codable, CaseIterable, Identifiable {
    case pribadi = "Pribadi"
    case pekerjaan = "Pekerjaan"
    case ide = "Ide"
    case lainnya = "Lainnya"

    public var id: String { rawValue }

    /// Name of the SF Symbol used to represent this category.
    public var symbolName: String {
        switch self {
        case .pribadi:   return "person.fill"
        case .pekerjaan: return "briefcase.fill"
        case .ide:       return "lightbulb.fill"
        case .lainnya:   return "tag.fill"
        }
    }
}
