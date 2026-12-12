import SwiftUI

@main
struct ShitngApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @StateObject private var model = GridMapViewModel()

    var body: some View {
        ZStack(alignment: .top) {
            GridMapSceneView(model: model).ignoresSafeArea()
            HStack(spacing: 10) {
                Button("Reset") { model.reset() }
                Button("Impulse") { model.impulse() }
                Toggle("Debug", isOn: $model.showDebug).fixedSize()
                Toggle("Camera", isOn: $model.cameraEnabled).fixedSize()
                Toggle("High quality", isOn: $model.highQuality).fixedSize()
            }
            .buttonStyle(.borderedProminent)
            .padding(12)
            .background(.ultraThinMaterial, in: Capsule())
            .padding(.top, 8)
        }
        .preferredColorScheme(.dark)
    }
}
