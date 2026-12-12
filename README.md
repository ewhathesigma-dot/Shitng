# Shitng — BMW M4 node-and-beam car simulator

This branch contains a SceneKit GridMap-style driving and crash-test environment for the BMW M4 prototype.

## GridMap environment
- 240 m grass perimeter with a 112 m concrete test pad and a visible 5 m measurement grid.
- Rectangular asphalt handling loop with painted lane dashes.
- Low, high and jump ramps, stepped platforms, and a raised bridge.
- 1 m, 2 m, 4 m and 8 m dynamic test cubes.
- Safety barriers, a crash-test wall, and low-poly perimeter hills.
- Directional sunlight, ambient fill lighting, and shadow support.

## Included source
- `GridMapLegacy/Physics/NodeBeamSuspensionSolver.swift`: four chassis nodes, six structural beams, four wheel hubs and spring/damper corners.
- `GridMapLegacy/Scene/GridMapSceneBuilder.swift`: GridMap ground, track, obstacles, ramps, platforms and scenery.
- `GridMapLegacy/Scene/GridMaterials.swift`: PBR materials for concrete, asphalt, grass, road paint and props.
- `GridMapLegacy/Assets/GridAssetLoader.swift`: GLB loading through GLTFSceneKit.
- `GridMapLegacy/UI/GridMapSceneView.swift`: SceneKit renderer, solver updates, collision impulse logging and reset/impulse/debug controls.
- `GridMapLegacy/ShitngApp.swift`: SwiftUI app entry point and landscape simulator UI.

## GLTFSceneKit dependency
The root `Package.swift` declares the GLTFSceneKit Swift Package dependency and exposes the simulator source as an iOS library product named `GridMapLegacy`. The dependency is fetched from the official repository's `master` branch.

This does **not** create an iOS app project or an IPA. The repository still has no `.xcodeproj` / `.xcworkspace`. A host iOS app target must include `ShitngApp.swift` as its app entry point and link the `GridMapLegacy` package product. Xcode and an Apple macOS build environment are required to build and sign an iOS app.

## BMW GLB model
The loader expects `GridMapLegacy/Assets/Models/bmw_m4_competition_2021.glb`.

The GLB binary is not included yet. Until that model is added, the app uses the procedural fallback car.

## Physics integration notes
The custom node-and-beam solver owns chassis and wheel-hub motion. SceneKit rigid bodies are used only for separate test props and static map geometry. The solver implementation was not changed as part of the GridMap environment update.

This is a prototype and has not been built or device-tested. The lateral term currently damps lateral velocity but is not a full wishbone geometry constraint. The car shell is a rigid visual driven by the four chassis corners; per-panel deformation, tire forces, steering and wheel rotation remain future work. Profile performance on-device before treating 60 FPS as achieved.
