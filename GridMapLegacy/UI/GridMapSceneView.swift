import SwiftUI
import UIKit
import SceneKit
import simd

struct GridMapSceneView: UIViewRepresentable {
    @ObservedObject var model: GridMapViewModel

    func makeCoordinator() -> GridMapCoordinator { GridMapCoordinator(model: model) }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = GridMapSceneBuilder.build(coordinator: context.coordinator)
        view.scene = scene
        view.delegate = context.coordinator
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false
        view.antialiasingMode = .multisampling4X
        view.preferredFramesPerSecond = 60
        view.rendersContinuously = true
        view.backgroundColor = .black
        scene.physicsWorld.contactDelegate = context.coordinator
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        view.debugOptions = model.showDebug ? [.showPhysicsShapes, .showBoundingBoxes] : []
        view.allowsCameraControl = model.cameraEnabled
        view.antialiasingMode = model.highQuality ? .multisampling4X : .none
        context.coordinator.applyPendingActions()
    }
}

final class GridMapViewModel: ObservableObject {
    @Published var showDebug = false
    @Published var cameraEnabled = true
    @Published var highQuality = true
    @Published var steerLeft = false
    @Published var steerRight = false
    @Published var throttle = false
    @Published var brake = false
    @Published var handbrake = false
    @Published var resetRequested = false
    @Published var impulseRequested = false

    func reset() { resetRequested.toggle() }
    func impulse() { impulseRequested.toggle() }
}

final class GridMapCoordinator: NSObject, SCNSceneRendererDelegate, SCNPhysicsContactDelegate {
    let model: GridMapViewModel
    weak var cameraNode: SCNNode?
    weak var carVisualNode: SCNNode?
    var solver: NodeBeamSuspensionSolver?
    private var lastReset = false
    private var lastImpulse = false

    init(model: GridMapViewModel) { self.model = model }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        solver?.step(atTime: time, physicsWorld: renderer.scene?.physicsWorld)
        syncCarVisual()
    }

    private func syncCarVisual() {
        guard let solver, let carVisualNode, solver.nodes.count >= 4 else { return }
        let nodes = solver.nodes
        let front = (nodes[0].position + nodes[1].position) * 0.5
        let rear = (nodes[2].position + nodes[3].position) * 0.5
        let left = (nodes[0].position + nodes[2].position) * 0.5
        let right = (nodes[1].position + nodes[3].position) * 0.5
        let center = (front + rear) * 0.5
        let longitudinal = simd_normalize(front - rear)
        let lateral = simd_normalize(right - left)
        let up = simd_normalize(simd_cross(longitudinal, lateral))
        let basis = simd_float3x3(columns: (lateral, up, longitudinal))
        carVisualNode.simdPosition = center - SIMD3<Float>(0, 0.5, 0)
        carVisualNode.simdOrientation = simd_quatf(basis)
    }

    func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        guard contact.collisionImpulse > 15 else { return }
        print("Collision impulse: \(contact.collisionImpulse)")
    }

    func applyPendingActions() {
        if model.resetRequested != lastReset {
            lastReset = model.resetRequested
            solver?.reset()
        }
        if model.impulseRequested != lastImpulse {
            lastImpulse = model.impulseRequested
            solver?.applyImpulse(SIMD3<Float>(0, 5_000, 0))
        }
    }
}
