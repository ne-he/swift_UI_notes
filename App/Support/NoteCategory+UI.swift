import SwiftUI
import SimpleNotesCore

/// UI-only extensions for core model types.
///
/// Colour belongs to the presentation layer, so it lives here rather than in
/// `SimpleNotesCore`, which keeps the core free of any SwiftUI dependency.
extension NoteCategory {
    var color: Color {
        switch self {
        case .pribadi:   return .blue
        case .pekerjaan: return .orange
        case .ide:       return .purple
        case .lainnya:   return .green
        }
    }
}
