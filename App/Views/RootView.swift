import SwiftUI
import SimpleNotesCore

/// Shows the animated splash, then crosses over to the notes list.
///
/// On the very first launch (and only then) it seeds a few sample notes so the
/// app never opens to a blank screen.
struct RootView: View {
    @EnvironmentObject private var viewModel: NotesViewModel
    @AppStorage("didSeedSampleData") private var didSeed = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            } else {
                NotesListView()
            }
        }
        .task {
            if !didSeed && viewModel.isEmpty {
                viewModel.loadSampleNotes()
                didSeed = true
            }
            try? await Task.sleep(nanoseconds: 1_300_000_000)
            withAnimation(.easeInOut(duration: 0.45)) {
                showSplash = false
            }
        }
    }
}
