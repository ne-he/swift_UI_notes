// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SimpleNotes",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        // The pure logic layer (models, persistence, view model). The SwiftUI
        // app in `App/` links against this product. Keeping it as a standalone
        // library is what makes the business logic unit-testable on CI without
        // ever touching the UI.
        .library(name: "SimpleNotesCore", targets: ["SimpleNotesCore"])
    ],
    targets: [
        .target(
            name: "SimpleNotesCore"
        ),
        .testTarget(
            name: "SimpleNotesCoreTests",
            dependencies: ["SimpleNotesCore"]
        )
    ]
)
