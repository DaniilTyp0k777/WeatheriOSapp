import SwiftUI
import NimbusKit

/// Temporary root view for milestone 1 (CI smoke build).
struct RootView: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [.blue, .indigo], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 8) {
                Text("Nimbus")
                    .font(.largeTitle.bold())
                Text("Версия ядра: \(NimbusKit.version)")
                    .font(.footnote)
            }
            .foregroundStyle(.white)
        }
    }
}

#Preview {
    RootView()
}
