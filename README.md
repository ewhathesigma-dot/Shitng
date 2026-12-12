# Shitng — BMW M4 node-and-beam car simulator

This branch adds the BMW M4 four-corner suspension and flexible chassis source.

## Included source
- `GridMapLegacy/Physics/NodeBeamSuspensionSolver.swift`: four chassis nodes, six structural beams, four wheel hubs and spring/damper corners.
- `GridMapLegacy/Scene/`: PBR materials and the SceneKit test environment.
- `GridMapLegacy/Assets/GridAssetLoader.swift`: GLB loading through GLTFSceneKit.
- `GridMapLegacy/UI/GridMapSceneView.swift`: SceneKit renderer, solver updates, collision impulse logging and reset/impulse/debug controls.
- `GridMapLegacy/ShitngApp.swift`: SwiftUI app entry point and landscape simulator UI.

## GLTFSceneKit dependency
The root `Package.swift` now declares the GLTFSceneKit Swift Package dependency and exposes the simulator source as an iOS library product named `GridMapLegacy`. The dependency is fetched from the official repository's `master` branch.

This makes the dependency declaration available to Swift Package Manager, but it does **not** create an iOS app project or an IPA. The repository still has no `.xcodeproj` / `.xcworkspace`. A host iOS app target must include `ShitngApp.swift` as its app entry point and link the `GridMapLegacy` package product. Xcode and an Apple macOS build environment are still required to build and sign an iOS app.

## Suspension values
- Chassis nodes: 4, each 180 kg.
- Frame beams: 6, stiffness 180,000, damping 4,500, break force 95,000.
- Wheel hubs: 4, each 28 kg, radius 0.45 m.
- Suspension: rest length 0.65 m, min 0.25 m, max 1.05 m.
- Spring rate 42,000; bump damping 5,200; rebound damping 3,100; lateral stiffness 120,000.

## BMW GLB model
The loader expects `GridMapLegacy/Assets/Models/bmw_m4_competition_2021.glb`.

The GLB binary is not included yet. The connected GitHub write action used here accepts text files only, so add that exact model file separately. Until then, the app uses the procedural fallback car.

## Physics integration notes
The custom node-and-beam solver owns chassis and wheel-hub motion. SceneKit dynamic rigid bodies are only used for separate test props. Do not attach a second dynamic SceneKit body to the solver-controlled chassis or wheel nodes.

This is a prototype and has not been built or device-tested. The lateral term currently damps lateral velocity but is not a full wishbone geometry constraint. The car shell is a rigid visual driven by the four chassis corners; per-panel deformation, tire forces, steering and wheel rotation remain future work. Profile performance on-device before treating 60 FPS as achieved.
