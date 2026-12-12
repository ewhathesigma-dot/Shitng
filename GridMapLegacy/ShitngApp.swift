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

    private var followCameraBinding: Binding<Bool> {
        Binding(
            get: { !model.cameraEnabled },
            set: { model.cameraEnabled = !$0 }
        )
    }

    var body: some View {
        ZStack {
            GridMapSceneView(model: model)
                .ignoresSafeArea()

            DrivingHUDView(
                showDebug: $model.showDebug,
                followCamera: followCameraBinding,
                highQuality: $model.highQuality,
                steerLeft: $model.steerLeft,
                steerRight: $model.steerRight,
                throttle: $model.throttle,
                brake: $model.brake,
                handbrake: $model.handbrake,
                onReset: { model.reset() },
                onImpulse: { model.impulse() }
            )
        }
        .preferredColorScheme(.dark)
    }
}
