# Architecture

SimpleNotes is split into two layers so that all business logic can be unit
tested without ever launching the UI.

```
┌──────────────────────────────────────────────────────────┐
│  App  (App/) — SwiftUI, iOS only                          │
│                                                            │
│   SimpleNotesApp → RootView → SplashView                   │
│                            └→ NotesListView                │
│                                 ├─ NoteRowView             │
│                                 ├─ FilterChip              │
│                                 ├─ EmptyStateView          │
│                                 └─ NoteEditorView (sheet)  │
│                                                            │
│   depends on ↓                                             │
├──────────────────────────────────────────────────────────┤
│  SimpleNotesCore  (Sources/) — pure Swift, no SwiftUI      │
│                                                            │
│   Models:       Note, NoteCategory, NoteSortOption         │
│   ViewModel:    NotesViewModel (ObservableObject)          │
│   Persistence:  NotesStore (protocol)                      │
│                  ├─ UserDefaultsNotesStore                 │
│                  └─ InMemoryNotesStore (tests/previews)    │
└──────────────────────────────────────────────────────────┘
              ▲
              │ @testable import
   Tests/SimpleNotesCoreTests
```

## Why two layers?

`SimpleNotesCore` is a plain Swift Package target with **no dependency on
SwiftUI or UIKit**. That has three payoffs:

1. **Testable** — the view model and persistence are exercised by fast,
   deterministic XCTest cases. No simulator, no UI, no flakiness.
2. **CI-friendly** — `swift build` and `swift test` run the core on a macOS
   GitHub Actions runner on every push. The green badge in the README reflects
   real, passing tests.
3. **Portable** — because persistence hides behind the `NotesStore` protocol,
   `UserDefaults` could later be swapped for files, SQLite, or a sync service
   without touching the view model or the views.

## MVVM, concretely

- **Model** — `Note` is an immutable-ish value type (`id` and `createdAt` are
  `let`). `NoteCategory` and `NoteSortOption` are enums that also carry their
  SF Symbol names.
- **ViewModel** — `NotesViewModel` is the single source of truth. It owns the
  notes array plus the search / filter / sort state, and exposes a computed
  `displayedNotes` that applies all three (pinned notes always float to the
  top). Every mutation persists through one private `persist()` funnel.
- **View** — SwiftUI views are thin. They render `displayedNotes` and forward
  user intent (`addNote`, `togglePin`, `delete(at:)`…) to the view model. UI-only
  concerns such as category colours live in `App/Support/NoteCategory+UI.swift`.

## A subtle correctness detail

When a filter or non-default sort is active, the order the `List` shows differs
from the underlying array. Swipe-to-delete hands back offsets **into the
displayed list**, so `NotesViewModel.delete(at:)` maps those offsets to note
`id`s via `displayedNotes` before removing them. This is covered directly by
`test_deleteAtOffsets_respectsActiveFilter`.

## Concurrency

`NotesViewModel` is annotated `@MainActor` — it backs the UI and is only ever
touched from the main thread. The XCTest cases are likewise `@MainActor`.
