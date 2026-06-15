import SwiftUI
import SimpleNotesCore

/// The main screen: a searchable, filterable, sortable list of notes with
/// swipe actions (pin / share / delete), an undo banner, and add/edit sheets.
struct NotesListView: View {
    @EnvironmentObject private var viewModel: NotesViewModel

    @State private var showingAddNote = false
    @State private var editingNote: Note?
    @State private var showDeleteAllConfirm = false
    @State private var showUndoBanner = false
    @State private var undoDismissTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar
                content
            }
            .navigationTitle("Catatan Saya")
            .searchable(text: $viewModel.searchText, prompt: "Cari judul atau isi…")
            .toolbar { toolbarContent }
            .safeAreaInset(edge: .bottom) { undoBanner }
            .sheet(isPresented: $showingAddNote) {
                NoteEditorView(mode: .add) { _, title, content, category in
                    viewModel.addNote(title: title, content: content, category: category)
                    Haptics.success()
                }
            }
            .sheet(item: $editingNote) { note in
                NoteEditorView(mode: .edit(note)) { id, title, content, category in
                    guard let id else { return }
                    viewModel.updateNote(id: id, title: title, content: content, category: category)
                    Haptics.success()
                }
            }
            .confirmationDialog(
                "Hapus semua catatan?",
                isPresented: $showDeleteAllConfirm,
                titleVisibility: .visible
            ) {
                Button("Hapus Semua (\(viewModel.notes.count))", role: .destructive) {
                    viewModel.deleteAll()
                    Haptics.warning()
                    flashUndo()
                }
                Button("Batal", role: .cancel) {}
            } message: {
                Text("Semua catatan akan dihapus. Kamu masih bisa mengurungkannya sesaat setelahnya.")
            }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var content: some View {
        if viewModel.displayedNotes.isEmpty {
            EmptyStateView(
                isSearching: !viewModel.searchText.trimmingCharacters(in: .whitespaces).isEmpty,
                hasFilter: viewModel.categoryFilter != nil,
                onCreate: { showingAddNote = true },
                onLoadSample: { withAnimation { viewModel.loadSampleNotes() } }
            )
        } else {
            list
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    title: "Semua",
                    systemImage: "tray.full",
                    count: viewModel.count(for: nil),
                    isSelected: viewModel.categoryFilter == nil
                ) {
                    withAnimation { viewModel.categoryFilter = nil }
                }

                ForEach(NoteCategory.allCases) { category in
                    FilterChip(
                        title: category.rawValue,
                        systemImage: category.symbolName,
                        count: viewModel.count(for: category),
                        isSelected: viewModel.categoryFilter == category,
                        tint: category.color
                    ) {
                        withAnimation {
                            viewModel.categoryFilter =
                                (viewModel.categoryFilter == category) ? nil : category
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
    }

    private var list: some View {
        List {
            ForEach(viewModel.displayedNotes) { note in
                NoteRowView(note: note)
                    .contentShape(Rectangle())
                    .onTapGesture { editingNote = note }
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            withAnimation { viewModel.togglePin(note) }
                            Haptics.light()
                        } label: {
                            Label(note.isPinned ? "Lepas" : "Sematkan",
                                  systemImage: note.isPinned ? "pin.slash.fill" : "pin.fill")
                        }
                        .tint(.orange)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            delete(note)
                        } label: {
                            Label("Hapus", systemImage: "trash")
                        }

                        ShareLink(item: shareText(for: note)) {
                            Label("Bagikan", systemImage: "square.and.arrow.up")
                        }
                        .tint(.blue)
                    }
            }
            .onDelete { offsets in
                viewModel.delete(at: offsets)
                Haptics.warning()
                flashUndo()
            }
        }
        .listStyle(.insetGrouped)
        .animation(.default, value: viewModel.displayedNotes)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            EditButton()
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Picker("Urutkan", selection: $viewModel.sortOption) {
                    ForEach(NoteSortOption.allCases) { option in
                        Label(option.rawValue, systemImage: option.symbolName).tag(option)
                    }
                }
            } label: {
                Label("Urutkan", systemImage: "arrow.up.arrow.down")
            }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                showingAddNote = true
            } label: {
                Image(systemName: "square.and.pencil")
            }
            .accessibilityLabel("Catatan baru")
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button {
                    withAnimation { viewModel.loadSampleNotes() }
                } label: {
                    Label("Muat Catatan Contoh", systemImage: "sparkles")
                }
                if !viewModel.notes.isEmpty {
                    Divider()
                    Button(role: .destructive) {
                        showDeleteAllConfirm = true
                    } label: {
                        Label("Hapus Semua", systemImage: "trash")
                    }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
    }

    // MARK: - Undo banner

    @ViewBuilder
    private var undoBanner: some View {
        if showUndoBanner && viewModel.canUndoDelete {
            HStack(spacing: 12) {
                Image(systemName: "trash")
                    .foregroundStyle(.secondary)
                Text("Catatan dihapus")
                    .font(.subheadline)
                Spacer()
                Button("Urungkan") {
                    withAnimation { viewModel.undoLastDelete() }
                    hideUndo()
                    Haptics.success()
                }
                .font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.quaternary, lineWidth: 0.5)
            )
            .padding(.horizontal)
            .padding(.bottom, 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    // MARK: - Actions

    private func delete(_ note: Note) {
        withAnimation { viewModel.delete(note) }
        Haptics.warning()
        flashUndo()
    }

    private func shareText(for note: Note) -> String {
        note.content.isEmpty ? note.title : "\(note.title)\n\n\(note.content)"
    }

    /// Shows the undo banner and schedules it to auto-dismiss after 4 seconds,
    /// resetting the timer if another delete happens in the meantime.
    private func flashUndo() {
        withAnimation { showUndoBanner = true }
        undoDismissTask?.cancel()
        undoDismissTask = Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled else { return }
            hideUndo()
        }
    }

    private func hideUndo() {
        withAnimation { showUndoBanner = false }
    }
}

#Preview {
    NotesListView()
        .environmentObject(NotesViewModel(store: InMemoryNotesStore(NotesViewModel.sampleNotes)))
}
