import Foundation

/// Ways the notes list can be ordered.
///
/// Pinned notes always float to the top regardless of the chosen option; this
/// only controls the order *within* the pinned and unpinned groups.
public enum NoteSortOption: String, CaseIterable, Identifiable {
    case newest = "Terbaru"
    case oldest = "Terlama"
    case lastUpdated = "Terakhir Diubah"
    case titleAZ = "Judul A–Z"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .newest:      return "arrow.down"
        case .oldest:      return "arrow.up"
        case .lastUpdated: return "clock.arrow.circlepath"
        case .titleAZ:     return "textformat"
        }
    }
}
