# Shitng — BMW M4 node-and-beam car simulator

This branch adds the requested BMW M4 four-corner suspension and flexible chassis source.

## Included source
- `GridMapLegacy/Physics/NodeBeamSuspensionSolver.swift`: four chassis nodes, six structural beams, four wheel hubs and spring/damper corners.
- `GridMapLegacy/Scene/`: PBR materials and the SceneKit test environment.
- `GridMapLegacy/Assets/GridAssetLoader.swift`: GLB loading through GLTFSceneKit.
- `GridMapLegacy/UI/GridMapSceneView.swift`: SceneKit renderer, solver updates, collision impulse logging and reset/impulse/debug controls.
- `GridMapLegacy/ShitngApp.swift`: SwiftUI app entry point and landscape simulator UI.

## Suspension values from your code
- Chassis nodes: 4, each 180 kg.
- Frame beams: 6, stiffness 180,000, damping 4,500, break force 95,000.
- Wheel hubs: 4, each 28 kg, radius 0.45 m.
- Suspension: rest length 0.65 m, min 0.25 m, max 1.05 m.
- Spring rate 42,000; bump damping 5,200; rebound damping 3,100; lateral stiffness 120,000.

## Xcode setup still required
The repository had only a README and no `.xcodeproj` when this branch was created. Add the Swift source folder to an iOS App target (SwiftUI, iOS 16+), and enable Landscape Left and Landscape Right in the app's supported orientations.

Add this Swift Package dependency:
- URL: https://github.com/magicien/GLTFSceneKit
- Product: `GLTFSceneKit`

## BMW GLB model
The loader expects:
`GridMapLegacy/Assets/Models/bmw_m4_competition_2021.glb`

The uploaded GLB could not be transferred by the connected GitHub file-writing action, which supports text content only. It is not in this branch yet. Add that exact file at the path above; until then the app uses a procedural fallback car.

## Physics integration notes
The custom node-and-beam solver owns chassis and wheel-hub motion. SceneKit dynamic rigid bodies are only used for separate test props. Do not attach a second dynamic SceneKit body to the solver-controlled chassis or wheel nodes.

This is a prototype, not yet a verified Xcode build. The current lateral term damps lateral velocity but is not a full wishbone geometry constraint. The car shell is currently a rigid visual driven by the four chassis corners; per-panel deformation, tire forces, steering and wheel rotation remain future work. 60 FPS must be profiled on-device.
