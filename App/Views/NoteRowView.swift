import SwiftUI
import SimpleNotesCore

/// One row in the notes list: category glyph, title (with pin indicator),
/// a two-line content preview, and a relative timestamp.
struct NoteRowView: View {
    let note: Note

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.locale = Locale(identifier: "id_ID")
        return formatter
    }()

    var body: some View {
        HStack(spacing: 12) {
            categoryGlyph

            VStack(alignment: .leading, spacing: 3) {
                titleRow

                if !note.content.isEmpty {
                    Text(note.content)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Text(dateText)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }

    private var categoryGlyph: some View {
        RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(note.category.color.opacity(0.15))
            .frame(width: 38, height: 38)
            .overlay(
                Image(systemName: note.category.symbolName)
                    .foregroundStyle(note.category.color)
            )
    }

    private var titleRow: some View {
        HStack(spacing: 6) {
            if note.isPinned {
                Image(systemName: "pin.fill")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
            Text(note.title)
                .font(.headline)
                .lineLimit(1)

            Spacer(minLength: 6)

            Text(note.category.rawValue)
                .font(.caption2.weight(.medium))
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(note.category.color.opacity(0.15), in: Capsule())
                .foregroundStyle(note.category.color)
        }
    }

    private var dateText: String {
        let reference = note.wasEdited ? note.updatedAt : note.createdAt
        let relative = Self.relativeFormatter.localizedString(for: reference, relativeTo: Date())
        return note.wasEdited ? "Diubah \(relative)" : relative
    }
}

#Preview {
    List {
        NoteRowView(note: Note(title: "Rapat tim", content: "Bahas roadmap kuartal depan.",
                               category: .pekerjaan, isPinned: true))
        NoteRowView(note: Note(title: "Belanja", content: "Kopi, telur, roti.",
                               category: .pribadi))
    }
}
