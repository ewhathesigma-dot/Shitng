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
        camera.zFar = 700
        let cameraNode = SCNNode()
        cameraNode.name = "GridCamera"
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 8, 15)
        cameraNode.look(at: SCNVector3(0, 1, 0))
        scene.rootNode.addChildNode(cameraNode)
        coordinator.cameraNode = cameraNode

        let sunNode = SCNNode()
        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 1_200
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowMapSize = CGSize(width: 1536, height: 1536)
        sun.shadowRadius = 3
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3.2, Float.pi / 5, 0)
        scene.rootNode.addChildNode(sunNode)

        let ground = SCNNode(geometry: SCNBox(width: 220, height: 1, length: 220, chamferRadius: 0))
        ground.name = "GridGround"
        ground.position = SCNVector3(0, -0.5, 0)
        ground.geometry?.firstMaterial = GridMaterials.concrete()
        ground.physicsBody = SCNPhysicsBody.static()
        scene.rootNode.addChildNode(ground)

        addProps(to: scene)

        let car = GridAssetLoader.loadGLB(named: "bmw_m4_competition_2021") ?? makeFallbackCar()
        car.name = "BMW_M4_Visual"
        car.scale = SCNVector3(0.01, 0.01, 0.01)
        car.position = SCNVector3(0, 3, 0)
        scene.rootNode.addChildNode(car)
        coordinator.carVisualNode = car

        coordinator.solver = NodeBeamSuspensionSolver.makeSuspensionRig(
            in: scene.rootNode, at: SIMD3<Float>(0, 3, 0)
        )
        return scene
    }

    private static func addProps(to scene: SCNScene) {
        addDynamicBox("gm_cube_1m", size: 1, at: SCNVector3(-3, 0.5, 0), mass: 18, scene: scene)
        addDynamicBox("gm_cube_2m", size: 2, at: SCNVector3(3, 1, 0), mass: 45, scene: scene)
        addDynamicBox("gm_cube_4m", size: 4, at: SCNVector3(8, 2, -5), mass: 120, scene: scene)
        addDynamicBox("gm_cube_8m", size: 8, at: SCNVector3(-12, 4, -8), mass: 350, scene: scene)

        let ramp = SCNNode(geometry: SCNBox(width: 5, height: 0.35, length: 3, chamferRadius: 0))
        ramp.name = "gm_ramp_01"
        ramp.position = SCNVector3(0, 0.45, -7)
        ramp.eulerAngles.z = -0.22
        ramp.geometry?.firstMaterial = GridMaterials.concrete()
        ramp.physicsBody = SCNPhysicsBody(type: .static,
            shape: SCNPhysicsShape(geometry: ramp.geometry!,
                options: [.type: SCNPhysicsShape.ShapeType.concavePolyhedron]))
        scene.rootNode.addChildNode(ramp)
    }

    private static func addDynamicBox(_ name: String, size: CGFloat, at position: SCNVector3,
                                      mass: CGFloat, scene: SCNScene) {
        let node = SCNNode(geometry: SCNBox(width: size, height: size, length: size, chamferRadius: 0.02))
        node.name = name
        node.position = position
        node.geometry?.firstMaterial = GridMaterials.paintedMetal(color: .systemOrange)
        let shape = SCNPhysicsShape(geometry: node.geometry!,
            options: [.type: SCNPhysicsShape.ShapeType.convexHull])
        let body = SCNPhysicsBody(type: .dynamic, shape: shape)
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
