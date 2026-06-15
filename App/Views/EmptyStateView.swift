import SwiftUI

/// Friendly placeholder shown when the list has nothing to display. Its copy
/// adapts to *why* it is empty: no notes at all, no search matches, or an empty
/// category filter.
struct EmptyStateView: View {
    let isSearching: Bool
    let hasFilter: Bool
    var onCreate: () -> Void = {}
    var onLoadSample: () -> Void = {}

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.system(size: 54, weight: .light))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.title3.weight(.semibold))

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if !isSearching && !hasFilter {
                HStack(spacing: 12) {
                    Button(action: onCreate) {
                        Label("Buat Catatan", systemImage: "square.and.pencil")
                    }
                    .buttonStyle(.borderedProminent)

                    Button(action: onLoadSample) {
                        Label("Muat Contoh", systemImage: "sparkles")
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.top, 4)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }

    private var iconName: String {
        if isSearching { return "magnifyingglass" }
        if hasFilter { return "line.3.horizontal.decrease.circle" }
        return "note.text"
    }

    private var title: String {
        if isSearching { return "Tidak ditemukan" }
        if hasFilter { return "Kategori masih kosong" }
        return "Belum ada catatan"
    }

    private var subtitle: String {
        if isSearching { return "Coba kata kunci lain, atau hapus pencarian." }
        if hasFilter { return "Belum ada catatan di kategori ini." }
        return "Ketuk tombol di bawah untuk membuat catatan pertamamu."
    }
}

#Preview("Kosong") {
    EmptyStateView(isSearching: false, hasFilter: false)
}

#Preview("Pencarian") {
    EmptyStateView(isSearching: true, hasFilter: false)
}
