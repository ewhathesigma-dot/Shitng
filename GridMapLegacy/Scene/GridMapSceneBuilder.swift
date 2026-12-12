import SceneKit
import UIKit
import simd

enum GridMapSceneBuilder {
    static func build(coordinator: GridMapCoordinator) -> SCNScene {
        let scene = SCNScene()
        scene.physicsWorld.gravity = SCNVector3(0, -9.81, 0)
        scene.background.contents = UIColor(red: 0.48, green: 0.67, blue: 0.86, alpha: 1)
        scene.lightingEnvironment.contents = UIColor(white: 0.72, alpha: 1)
        scene.lightingEnvironment.intensity = 0.85

        let camera = SCNCamera()
        camera.wantsHDR = true
        camera.bloomThreshold = 1.2
        camera.bloomIntensity = 0.18
        camera.bloomBlurRadius = 5
        camera.zNear = 0.1
        camera.zFar = 900
        let cameraNode = SCNNode()
        cameraNode.name = "GridCamera"
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 9, 19)
        cameraNode.look(at: SCNVector3(0, 1, 0))
        scene.rootNode.addChildNode(cameraNode)
        coordinator.cameraNode = cameraNode

        addLighting(to: scene)
        addGround(to: scene)
        addGridLines(to: scene)
        addRoadCourse(to: scene)
        addTestZones(to: scene)
        addScenery(to: scene)

        let car: SCNNode
        if let importedCar = GridAssetLoader.loadGLB(named: "bmw_m4_competition_2021") {
            // GridAssetLoader normalizes the GLB to real-world meter scale.
            car = importedCar
        } else {
            // The procedural fallback is already authored in meters; do not shrink it like a GLB in centimeters.
            car = BMWModelBuilder.makeBMWNode()
        }
        car.name = "BMW_M4_Visual"
        car.position = SCNVector3(0, 3, 0)
        scene.rootNode.addChildNode(car)
        coordinator.carVisualNode = car

        coordinator.solver = NodeBeamSuspensionSolver.makeSuspensionRig(
            in: scene.rootNode, at: SIMD3<Float>(0, 3, 0)
        )
        return scene
    }

    private static func addLighting(to scene: SCNScene) {
        let sunNode = SCNNode()
        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 1_350
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowMapSize = CGSize(width: 2048, height: 2048)
        sun.shadowRadius = 3
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3.2, Float.pi / 5, 0)
        scene.rootNode.addChildNode(sunNode)

        let fillNode = SCNNode()
        fillNode.light = SCNLight()
        fillNode.light?.type = .ambient
        fillNode.light?.color = UIColor(white: 0.72, alpha: 1)
        fillNode.light?.intensity = 280
        scene.rootNode.addChildNode(fillNode)
    }

    private static func addGround(to scene: SCNScene) {
        let ground = SCNNode(geometry: SCNBox(width: 240, height: 1, length: 240, chamferRadius: 0))
        ground.name = "GridGround"
        ground.position = SCNVector3(0, -0.5, 0)
        ground.geometry?.firstMaterial = GridMaterials.grass()
        ground.physicsBody = SCNPhysicsBody.static()
        scene.rootNode.addChildNode(ground)

        let pad = SCNNode(geometry: SCNBox(width: 112, height: 0.12, length: 112, chamferRadius: 0))
        pad.name = "GridMapConcretePad"
        pad.position = SCNVector3(0, 0.02, 0)
        pad.geometry?.firstMaterial = GridMaterials.concrete()
        pad.physicsBody = SCNPhysicsBody.static()
        scene.rootNode.addChildNode(pad)
    }

    private static func addGridLines(to scene: SCNScene) {
        for coordinate in stride(from: -50, through: 50, by: 5) {
            addStaticBox("grid_x_\(coordinate)", size: SCNVector3(0.035, 0.012, 100),
                         at: SCNVector3(CGFloat(coordinate), 0.09, 0), material: GridMaterials.gridLine(), scene: scene)
            addStaticBox("grid_z_\(coordinate)", size: SCNVector3(100, 0.012, 0.035),
                         at: SCNVector3(0, 0.09, CGFloat(coordinate)), material: GridMaterials.gridLine(), scene: scene)
        }
    }

    private static func addRoadCourse(to scene: SCNScene) {
        // Four broad asphalt straights form a simple rectangular handling loop.
        addStaticBox("track_north", size: SCNVector3(78, 0.16, 8), at: SCNVector3(0, 0.16, -43),
                     material: GridMaterials.asphalt(), scene: scene)
        addStaticBox("track_south", size: SCNVector3(78, 0.16, 8), at: SCNVector3(0, 0.16, 43),
                     material: GridMaterials.asphalt(), scene: scene)
        addStaticBox("track_east", size: SCNVector3(8, 0.16, 78), at: SCNVector3(43, 0.16, 0),
                     material: GridMaterials.asphalt(), scene: scene)
        addStaticBox("track_west", size: SCNVector3(8, 0.16, 78), at: SCNVector3(-43, 0.16, 0),
                     material: GridMaterials.asphalt(), scene: scene)

        for x in stride(from: -34, through: 34, by: 8) {
            addStaticBox("north_dash_\(x)", size: SCNVector3(3.2, 0.025, 0.18),
                         at: SCNVector3(CGFloat(x), 0.255, -43), material: GridMaterials.roadPaint(), scene: scene)
            addStaticBox("south_dash_\(x)", size: SCNVector3(3.2, 0.025, 0.18),
                         at: SCNVector3(CGFloat(x), 0.255, 43), material: GridMaterials.roadPaint(), scene: scene)
        }
        for z in stride(from: -34, through: 34, by: 8) {
            addStaticBox("east_dash_\(z)", size: SCNVector3(0.18, 0.025, 3.2),
                         at: SCNVector3(43, 0.255, CGFloat(z)), material: GridMaterials.roadPaint(), scene: scene)
            addStaticBox("west_dash_\(z)", size: SCNVector3(0.18, 0.025, 3.2),
                         at: SCNVector3(-43, 0.255, CGFloat(z)), material: GridMaterials.roadPaint(), scene: scene)
        }
    }

    private static func addTestZones(to scene: SCNScene) {
        // Original measurement props remain available in the central test area.
        addDynamicBox("gm_cube_1m", size: 1, at: SCNVector3(-7, 0.62, 5), mass: 18, scene: scene)
        addDynamicBox("gm_cube_2m", size: 2, at: SCNVector3(8, 1.12, 5), mass: 45, scene: scene)
        addDynamicBox("gm_cube_4m", size: 4, at: SCNVector3(17, 2.12, -7), mass: 120, scene: scene)
        addDynamicBox("gm_cube_8m", size: 8, at: SCNVector3(-19, 4.12, -12), mass: 350, scene: scene)

        addRamp("gm_ramp_low", width: 7, length: 8, at: SCNVector3(-16, 0.9, 17), angle: -0.22, scene: scene)
        addRamp("gm_ramp_high", width: 9, length: 13, at: SCNVector3(17, 1.25, 20), angle: -0.34, scene: scene)
        addRamp("gm_jump_ramp", width: 8, length: 10, at: SCNVector3(0, 1.05, -22), angle: 0.3, scene: scene)

        // Stepped platforms and a short raised bridge.
        addStaticBox("platform_low", size: SCNVector3(12, 0.8, 10), at: SCNVector3(-27, 0.5, -22),
                     material: GridMaterials.paintedMetal(color: .systemGray), scene: scene)
        addStaticBox("platform_high", size: SCNVector3(10, 1.8, 10), at: SCNVector3(-27, 1, -7),
                     material: GridMaterials.paintedMetal(color: .systemGray2), scene: scene)
        addStaticBox("bridge_deck", size: SCNVector3(7, 0.55, 22), at: SCNVector3(27, 2.2, 0),
                     material: GridMaterials.concrete(), scene: scene)
        for x: CGFloat in [-29.7, 29.7] {
            addStaticBox("bridge_pillar_\(x)", size: SCNVector3(0.8, 2.2, 1),
                         at: SCNVector3(x, 1.1, 0), material: GridMaterials.paintedMetal(color: .darkGray), scene: scene)
        }

        // Soft barrier blocks and crash-test wall.
        for index in 0..<8 {
            addStaticBox("barrier_\(index)", size: SCNVector3(2.2, 1.1, 0.8),
                         at: SCNVector3(-8 + CGFloat(index) * 2.3, 0.65, -34),
                         material: GridMaterials.safetyYellow(), scene: scene)
        }
        addStaticBox("crash_wall", size: SCNVector3(18, 4, 1), at: SCNVector3(0, 2, 31),
                     material: GridMaterials.paintedMetal(color: .systemGray), scene: scene)
    }

    private static func addScenery(to scene: SCNScene) {
        // Low-poly perimeter hills frame the map without obstructing the driving area.
        let hillPositions: [(Float, Float, Float, Float, Float, Float)] = [
            (-82, 7, -72, 32, 14, 28), (-78, 5, 65, 34, 10, 30),
            (78, 8, -68, 30, 16, 34), (82, 5, 72, 36, 10, 28),
            (0, 8, -98, 70, 16, 26), (0, 7, 98, 68, 14, 25)
        ]
        for (index, item) in hillPositions.enumerated() {
            let hill = SCNNode(geometry: SCNSphere(radius: 1))
            hill.name = "perimeter_hill_\(index)"
            hill.scale = SCNVector3(item.3, item.4, item.5)
            hill.position = SCNVector3(item.0, item.1, item.2)
            hill.geometry?.firstMaterial = GridMaterials.grass()
            hill.physicsBody = SCNPhysicsBody.static()
            scene.rootNode.addChildNode(hill)
        }

        // Scattered low concrete blocks give the perimeter a sense of scale.
        for index in 0..<12 {
            let side: Float = index.isMultiple(of: 2) ? -1 : 1
            let x = side * (58 + Float(index % 3) * 5)
            let z = Float(index / 2) * 13 - 32
            addStaticBox("perimeter_block_\(index)", size: SCNVector3(4, 2, 4),
                         at: SCNVector3(x, 1, z), material: GridMaterials.paintedMetal(color: .systemGray), scene: scene)
        }
    }

    private static func addRamp(_ name: String, width: CGFloat, length: CGFloat,
                                at position: SCNVector3, angle: Float, scene: SCNScene) {
        let ramp = SCNNode(geometry: SCNBox(width: width, height: 0.45, length: length, chamferRadius: 0.08))
        ramp.name = name
        let safeCenterY = 0.305 + Float(length) * 0.5 * abs(sin(angle))
        ramp.position = SCNVector3(position.x, max(Float(position.y), safeCenterY), position.z)
        ramp.eulerAngles.x = angle
        ramp.geometry?.firstMaterial = GridMaterials.concrete()
        ramp.physicsBody = SCNPhysicsBody.static()
        scene.rootNode.addChildNode(ramp)
    }

    private static func addStaticBox(_ name: String, size: SCNVector3, at position: SCNVector3,
                                     material: SCNMaterial, scene: SCNScene) {
        let node = SCNNode(geometry: SCNBox(width: CGFloat(size.x), height: CGFloat(size.y),
                                            length: CGFloat(size.z), chamferRadius: 0))
        node.name = name
        node.position = position
        node.geometry?.firstMaterial = material
        node.physicsBody = SCNPhysicsBody.static()
        scene.rootNode.addChildNode(node)
    }

    private static func addDynamicBox(_ name: String, size: CGFloat, at position: SCNVector3,
                                      mass: CGFloat, scene: SCNScene) {
        let node = SCNNode(geometry: SCNBox(width: size, height: size, length: size, chamferRadius: 0.02))
        node.name = name
        node.position = position
        node.geometry?.firstMaterial = GridMaterials.paintedMetal(color: .systemOrange)
        let body = SCNPhysicsBody(type: .dynamic, shape: SCNPhysicsShape(geometry: node.geometry!))
        body.mass = mass
        body.friction = 0.7
        body.restitution = 0.12
        node.physicsBody = body
        scene.rootNode.addChildNode(node)
    }

    private static func makeFallbackCar() -> SCNNode {
        let root = SCNNode()
        let body = SCNNode(geometry: SCNBox(width: 2, height: 0.55, length: 4.2, chamferRadius: 0.22))
        body.position.y = 0.65
        body.geometry?.firstMaterial = GridMaterials.paintedMetal(color: .systemBlue)
        root.addChildNode(body)
        let cabin = SCNNode(geometry: SCNBox(width: 1.65, height: 0.65, length: 1.9, chamferRadius: 0.25))
        cabin.position = SCNVector3(0, 1.15, -0.1)
        cabin.geometry?.firstMaterial = GridMaterials.pbr(
            diffuse: UIColor(white: 0.08, alpha: 1), roughness: 0.18, metalness: 0.2)
        root.addChildNode(cabin)
        return root
    }
}
