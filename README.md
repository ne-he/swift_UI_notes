<div align="center">

# 📝 SimpleNotes

**A clean, well-architected SwiftUI notes app, built to be read, not just run.**

Tambah, ubah, cari, filter, urutkan, sematkan, bagikan, dan urungkan-hapus catatan.
Logika inti dipisah dari UI sehingga bisa di-_unit test_ sepenuhnya.

[![CI](https://github.com/ne-he/swift_UI_notes/actions/workflows/ci.yml/badge.svg)](https://github.com/ne-he/swift_UI_notes/actions/workflows/ci.yml)
![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift&logoColor=white)
![Platform](https://img.shields.io/badge/iOS-16%2B-blue?logo=apple)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-1575F9)
![License](https://img.shields.io/badge/license-MIT-green)

<img src="docs/preview.svg" alt="Preview UI SimpleNotes: splash, daftar catatan, dan editor" width="100%">

<sub>↑ Mockup vektor antarmuka. Render aktual berjalan di iOS Simulator / perangkat lewat Xcode.</sub>

</div>

---

## ✨ Fitur

| | |
|---|---|
| 🗂 **Kategori** | Pribadi, Pekerjaan, Ide, dan Lainnya, masing-masing dengan ikon & warna |
| 🔎 **Pencarian** | Cari real-time di judul **dan** isi, tidak peka huruf besar/kecil |
| 🧮 **Filter & urutkan** | Filter per kategori + urutan Terbaru / Terlama / Terakhir Diubah / Judul A–Z |
| 📌 **Pin** | Catatan tersemat selalu di paling atas |
| ↩️ **Undo hapus** | Banner "Urungkan" muncul setelah menghapus (termasuk "Hapus Semua") |
| 📤 **Bagikan** | Geser baris untuk membagikan lewat `ShareLink` |
| ✍️ **Editor cerdas** | Validasi judul, hitung kata & karakter, fokus otomatis |
| 💾 **Persistensi** | Tersimpan otomatis ke `UserDefaults` di balik protokol `NotesStore` |
| 🎬 **Splash** | Animasi spring singkat + seed contоh data saat pertama dibuka |
| 📱 **Haptics & empty state** | Umpan balik taktil dan placeholder yang menyesuaikan konteks |

## 🏗 Arsitektur singkat

MVVM dengan dua lapisan terpisah. Selengkapnya di **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**.

```
App/  ─────────────  SwiftUI (iOS)         →  depends on  →  Sources/  ── SimpleNotesCore (pure Swift)
  SimpleNotesApp                                               Models / NotesViewModel / NotesStore
  RootView · SplashView · NotesListView                                          ▲
  NoteRowView · NoteEditorView · …                                               │ @testable import
                                                              Tests/  ── SimpleNotesCoreTests
```

Inti (`SimpleNotesCore`) **tidak meng-import SwiftUI/UIKit sama sekali**, sehingga:

- bisa diuji cepat & deterministik tanpa simulator,
- dibangun + dites di **CI** tiap push (lihat badge di atas),
- persistensi bisa ditukar (file/DB/cloud) tanpa menyentuh view.

## 📁 Struktur proyek

```
.
├── Package.swift                  # SPM: library SimpleNotesCore + test target
├── project.yml                    # XcodeGen: definisi target aplikasi iOS
├── Sources/SimpleNotesCore/
│   ├── Models/                    # Note, NoteCategory, NoteSortOption
│   ├── Persistence/               # NotesStore + UserDefaults/InMemory
│   └── ViewModels/                # NotesViewModel
├── Tests/SimpleNotesCoreTests/    # unit test (view model, persistence, model)
├── App/                           # aplikasi SwiftUI (dibangun via Xcode)
│   ├── SimpleNotesApp.swift
│   ├── Views/  · Support/  · Views/Components/
├── .github/workflows/ci.yml       # GitHub Actions
└── docs/                          # ARCHITECTURE.md + preview.svg
```

## 🚀 Menjalankan

### 1. Uji & bangun logika inti (cross-platform, tanpa Xcode penuh)

```bash
swift build      # kompilasi SimpleNotesCore
swift test       # jalankan seluruh unit test
```

### 2. Jalankan aplikasi iOS

Aplikasi memakai [XcodeGen](https://github.com/yonaskolb/XcodeGen) agar bebas konflik `.xcodeproj`:

```bash
brew install xcodegen      # sekali saja
xcodegen generate          # hasilkan SimpleNotes.xcodeproj
open SimpleNotes.xcodeproj # ⌘R di simulator iPhone (iOS 16+)
```

> Belum punya XcodeGen? Buat saja App target iOS baru di Xcode, tambahkan paket lokal
> ini sebagai dependensi (`File ▸ Add Package Dependencies… ▸ Add Local`), lalu masukkan
> berkas di `App/`. `@main` ada di `App/SimpleNotesApp.swift`.

## 🧪 Pengujian

`swift test` menjalankan ~25 kasus uji yang mencakup, antara lain:

- penambahan/pembaruan catatan (termasuk _trimming_ & penanda "diubah"),
- pencarian & filter kategori beserta penghitung,
- pengurutan dan **pin selalu di atas**,
- **pemetaan offset hapus saat filter aktif** (bug klasik yang gampang lolos),
- undo hapus tunggal & "hapus semua",
- _round-trip_ Codable dan penanganan data rusak pada store.

## 🛠 Teknologi

`Swift 5.9` · `SwiftUI` · `Combine` · `Swift Package Manager` · `XCTest` · `UserDefaults` · `XcodeGen` · `GitHub Actions`

## 🗺 Roadmap

- [ ] Sinkronisasi iCloud (CloudKit) di balik `NotesStore`
- [ ] Rich text / checklist
- [ ] Widget & App Intents (Siri/Shortcuts)
- [ ] Localization penuh (EN/ID) via `String catalogs`
- [ ] Snapshot test untuk view

## 📄 Lisensi

[MIT](LICENSE) © 2026 Nehemiah ([@ne-he](https://github.com/ne-he))
