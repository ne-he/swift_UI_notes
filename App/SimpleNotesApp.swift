import SwiftUI
import SimpleNotesCore

/// App entry point.
///
/// A single `NotesViewModel` is created here, backed by the real
/// `UserDefaults` store, and injected into the environment so every screen
/// shares one source of truth.
@main
struct SimpleNotesApp: App {
    @StateObject private var viewModel = NotesViewModel(store: UserDefaultsNotesStore())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(viewModel)
        }
    }
}
