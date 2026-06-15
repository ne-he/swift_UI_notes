import SwiftUI

/// Brief, animated launch screen: the icon and wordmark spring into place over
/// a soft accent-coloured gradient.
struct SplashView: View {
    @State private var opacity = 0.0
    @State private var scale = 0.85

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.accentColor.opacity(0.18), Color(.systemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "note.text")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 84, height: 84)
                    .foregroundStyle(Color.accentColor)

                Text("SimpleNotes")
                    .font(.largeTitle.bold())

                Text("Catatan sederhana, hidup lebih teratur.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                opacity = 1
                scale = 1
            }
        }
    }
}

#Preview {
    SplashView()
}
