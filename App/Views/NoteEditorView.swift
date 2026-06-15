import SwiftUI
import SimpleNotesCore

/// A single form used for both creating and editing a note. The `mode` decides
/// the title, the seeded fields, and the id passed back on save.
///
/// `onSave` reports `(id?, title, content, category)`; `id` is `nil` when
/// adding so the caller knows to create rather than update.
struct NoteEditorView: View {
    enum Mode {
        case add
        case edit(Note)
    }

    let mode: Mode
    let onSave: (UUID?, String, String, NoteCategory) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var content: String
    @State private var category: NoteCategory
    @FocusState private var focusedField: Field?

    private enum Field { case title, content }

    init(mode: Mode, onSave: @escaping (UUID?, String, String, NoteCategory) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .add:
            _title = State(initialValue: "")
            _content = State(initialValue: "")
            _category = State(initialValue: .lainnya)
        case .edit(let note):
            _title = State(initialValue: note.title)
            _content = State(initialValue: note.content)
            _category = State(initialValue: note.category)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Judul") {
                    TextField("Judul catatan", text: $title)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .content }
                }

                Section("Kategori") {
                    Picker("Kategori", selection: $category) {
                        ForEach(NoteCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.symbolName)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section {
                    TextEditor(text: $content)
                        .frame(minHeight: 180)
                        .focused($focusedField, equals: .content)
                } header: {
                    Text("Isi")
                } footer: {
                    Text("\(wordCount) kata · \(content.count) karakter")
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Simpan") {
                        onSave(editingID, title, content, category)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }
            }
            .onAppear {
                if case .add = mode { focusedField = .title }
            }
        }
    }

    // MARK: - Derived

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var wordCount: Int {
        content.split { $0 == " " || $0.isNewline }.count
    }

    private var navigationTitle: String {
        if case .add = mode { return "Catatan Baru" }
        return "Edit Catatan"
    }

    private var editingID: UUID? {
        if case .edit(let note) = mode { return note.id }
        return nil
    }
}

#Preview("Tambah") {
    NoteEditorView(mode: .add) { _, _, _, _ in }
}

#Preview("Edit") {
    NoteEditorView(mode: .edit(Note(title: "Contoh", content: "Isi catatan.", category: .ide))) { _, _, _, _ in }
}
