import Foundation
import SceneKit
import simd

struct PhysicsNode {
    var position: SIMD3<Float>
    var velocity: SIMD3<Float> = .zero
    var force: SIMD3<Float> = .zero
    var mass: Float
    var isPinned = false
    var visualNode: SCNNode?

    var inverseMass: Float { isPinned || mass <= 0 ? 0 : 1 / mass }
}

struct StructuralBeam {
    let nodeA: Int
    let nodeB: Int
    var restLength: Float
    var stiffness: Float
    var damping: Float
    var breakForce: Float? = nil
    var isBroken = false
}

struct SuspensionCorner {
    let chassisNodeIndex: Int
    let wheelNodeIndex: Int
    let restLength: Float
    let minLength: Float
    let maxLength: Float
    let springRate: Float
    let bumpDamping: Float
    let reboundDamping: Float
    let wheelRadius: Float
    let lateralStiffness: Float
    var wheelVisualNode: SCNNode?
}

final class NodeBeamSuspensionSolver {
    var nodes: [PhysicsNode] = []
    var beams: [StructuralBeam] = []
    var suspensions: [SuspensionCorner] = []

    var gravity = SIMD3<Float>(0, -9.81, 0)
    var groundY: Float = 0
    var groundFriction: Float = 0.85
    var groundRestitution: Float = 0.12
    var substeps = 6
    var maxDeltaTime: TimeInterval = 1.0 / 30.0
    var globalDamping: Float = 0.12

    private var previousTime: TimeInterval?
    private(set) var brokenBeamCount = 0

    func resetClock() { previousTime = nil }

    func reset(to positions: [SIMD3<Float>]? = nil) {
        if let positions, positions.count == nodes.count {
            for index in nodes.indices {
                nodes[index].position = positions[index]
            }
        }
        for index in nodes.indices {
            nodes[index].velocity = .zero
            nodes[index].force = .zero
        }
        for index in beams.indices { beams[index].isBroken = false }
        brokenBeamCount = 0
        resetClock()
        syncVisualNodes()
    }

    func applyImpulse(_ impulse: SIMD3<Float>) {
        let movable = nodes.indices.filter { nodes[$0].inverseMass > 0 }
        guard !movable.isEmpty else { return }
        let impulsePerNode = impulse / Float(movable.count)
        for index in movable {
            nodes[index].velocity += impulsePerNode * nodes[index].inverseMass
        }
    }

    func step(atTime time: TimeInterval, physicsWorld: SCNPhysicsWorld? = nil) {
        defer { previousTime = time }
        guard let previousTime else { return }
        let elapsed = time - previousTime
        guard elapsed > 0 else { return }

        let dt = Float(min(elapsed, maxDeltaTime))
        let stepCount = min(max(substeps, 1), 8)
        let stepDuration = dt / Float(stepCount)

        for _ in 0..<stepCount {
            integrateSubstep(dt: stepDuration, physicsWorld: physicsWorld)
        }
        syncVisualNodes()
    }

    private func integrateSubstep(dt: Float, physicsWorld: SCNPhysicsWorld?) {
        for index in nodes.indices {
            nodes[index].force = nodes[index].isPinned ? .zero : gravity * nodes[index].mass
        }

        for index in beams.indices where !beams[index].isBroken {
            let beam = beams[index]
            guard nodes.indices.contains(beam.nodeA), nodes.indices.contains(beam.nodeB) else { continue }

            let delta = nodes[beam.nodeB].position - nodes[beam.nodeA].position
            let length = simd_length(delta)
            guard length > 1e-5 else { continue }

            let direction = delta / length
            let relativeVelocity = nodes[beam.nodeB].velocity - nodes[beam.nodeA].velocity
            let axialVelocity = simd_dot(relativeVelocity, direction)
            let magnitude = beam.stiffness * (length - beam.restLength)
                + beam.damping * axialVelocity

            if let threshold = beam.breakForce, abs(magnitude) > threshold {
                beams[index].isBroken = true
                brokenBeamCount += 1
                continue
            }

            let force = direction * magnitude
            nodes[beam.nodeA].force += force
            nodes[beam.nodeB].force -= force
        }

        for suspension in suspensions {
            let chassis = suspension.chassisNodeIndex
            let wheel = suspension.wheelNodeIndex
            guard nodes.indices.contains(chassis), nodes.indices.contains(wheel) else { continue }

            let delta = nodes[wheel].position - nodes[chassis].position
            let length = simd_length(delta)
            guard length > 1e-5 else { continue }

            let direction = delta / length
            let relativeVelocity = nodes[wheel].velocity - nodes[chassis].velocity
            let radialVelocity = simd_dot(relativeVelocity, direction)
            let clampedLength = min(max(length, suspension.minLength), suspension.maxLength)
            let travelError = length - clampedLength
            let springError = suspension.restLength - clampedLength
            let damping = radialVelocity < 0 ? suspension.bumpDamping : suspension.reboundDamping

            let axialForce = suspension.springRate * springError - damping * radialVelocity
            let lateralVelocity = relativeVelocity - direction * radialVelocity
            let lateralForce = -lateralVelocity * (suspension.lateralStiffness * 0.015)
            let suspensionForce = direction * axialForce + lateralForce

            nodes[wheel].force += suspensionForce
            nodes[chassis].force -= suspensionForce

            if travelError != 0 {
                let stopForce = -direction * (travelError * suspension.springRate * 2)
                nodes[wheel].force += stopForce
                nodes[chassis].force -= stopForce
            }

            resolveWheelGround(wheel, radius: suspension.wheelRadius,
                               friction: groundFriction, physicsWorld: physicsWorld, dt: dt)
        }

        for index in nodes.indices where nodes[index].inverseMass > 0 {
            let inverseMass = nodes[index].inverseMass
            nodes[index].velocity += nodes[index].force * inverseMass * dt
            nodes[index].velocity *= max(0, 1 - globalDamping * dt)
            nodes[index].position += nodes[index].velocity * dt

            if nodes[index].position.y < groundY {
                nodes[index].position.y = groundY
                if nodes[index].velocity.y < 0 {
                    nodes[index].velocity.y = -nodes[index].velocity.y * groundRestitution
                    nodes[index].velocity.x *= max(0, 1 - groundFriction * dt * 12)
                    nodes[index].velocity.z *= max(0, 1 - groundFriction * dt * 12)
                }
            }
        }
    }

    private func resolveWheelGround(_ wheelIndex: Int, radius: Float, friction: Float,
                                    physicsWorld: SCNPhysicsWorld?, dt: Float) {
        let position = nodes[wheelIndex].position
        var surfaceY = groundY
        var surfaceNormal = SIMD3<Float>(0, 1, 0)

        if let physicsWorld {
            let start = SCNVector3(position.x, position.y + radius + 0.5, position.z)
            let end = SCNVector3(position.x, groundY - 10, position.z)
            let options: [SCNPhysicsWorld.TestOption: Any] = [
                .searchMode: SCNPhysicsWorld.TestSearchMode.closest
            ]
            if let hit = physicsWorld.rayTestWithSegment(from: start, to: end, options: options).first {
                surfaceY = Float(hit.worldCoordinates.y)
                surfaceNormal = simd_normalize(SIMD3<Float>(
                    Float(hit.worldNormal.x), Float(hit.worldNormal.y), Float(hit.worldNormal.z)
                ))
            }
        }

        let penetration = surfaceY + radius - nodes[wheelIndex].position.y
        guard penetration > 0 else { return }

        nodes[wheelIndex].position += surfaceNormal * penetration
        let normalSpeed = simd_dot(nodes[wheelIndex].velocity, surfaceNormal)
        if normalSpeed < 0 {
            nodes[wheelIndex].velocity -= surfaceNormal * ((1 + groundRestitution) * normalSpeed)
        }

        let tangentVelocity = nodes[wheelIndex].velocity
            - surfaceNormal * simd_dot(nodes[wheelIndex].velocity, surfaceNormal)
        nodes[wheelIndex].velocity -= tangentVelocity * min(1, friction * dt * 18)
    }

    private func syncVisualNodes() {
        for node in nodes {
            node.visualNode?.simdPosition = node.position
        }
        for suspension in suspensions where nodes.indices.contains(suspension.wheelNodeIndex) {
            suspension.wheelVisualNode?.simdPosition = nodes[suspension.wheelNodeIndex].position
        }
    }
}

// The BMW M4's four chassis corners, six frame beams and four spring/damper corners.
extension NodeBeamSuspensionSolver {
    static func makeSuspensionRig(
        in rootNode: SCNNode,
        at origin: SIMD3<Float> = SIMD3<Float>(0, 3.0, 0)
    ) -> NodeBeamSuspensionSolver {
        let solver = NodeBeamSuspensionSolver()
        let halfW: Float = 1.0
        let halfL: Float = 1.8
        let deckHeight: Float = 0.5

        let chassisOffsets: [SIMD3<Float>] = [
            SIMD3<Float>(-halfW, deckHeight, halfL),
            SIMD3<Float>( halfW, deckHeight, halfL),
            SIMD3<Float>(-halfW, deckHeight, -halfL),
            SIMD3<Float>( halfW, deckHeight, -halfL)
        ]

        for (index, offset) in chassisOffsets.enumerated() {
            let sphere = SCNNode(geometry: SCNSphere(radius: 0.14))
            sphere.name = "ChassisNode_\(index)"
            sphere.geometry?.firstMaterial = GridMaterials.paintedMetal(color: .systemOrange)
            rootNode.addChildNode(sphere)
            solver.nodes.append(PhysicsNode(
                position: origin + offset,
                velocity: .zero,
                mass: 180,
                visualNode: sphere
            ))
        }

        let framePairs = [(0, 1), (2, 3), (0, 2), (1, 3), (0, 3), (1, 2)]
        for (a, b) in framePairs {
            let restLength = simd_length(solver.nodes[b].position - solver.nodes[a].position)
            solver.beams.append(StructuralBeam(
                nodeA: a, nodeB: b, restLength: restLength,
                stiffness: 180_000, damping: 4_500, breakForce: 95_000
            ))
        }

        let wheelRadius: Float = 0.45
        let strutRestLength: Float = 0.65

        for chassisIndex in 0..<4 {
            let chassisPosition = solver.nodes[chassisIndex].position
            let wheelPosition = SIMD3<Float>(
                chassisPosition.x,
                chassisPosition.y - strutRestLength,
                chassisPosition.z
            )

            let wheelGeometry = SCNCylinder(radius: CGFloat(wheelRadius), height: 0.28)
            wheelGeometry.firstMaterial = GridMaterials.rubber()
            let wheelNode = SCNNode(geometry: wheelGeometry)
            wheelNode.name = "WheelHub_\(chassisIndex)"
            wheelNode.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
            rootNode.addChildNode(wheelNode)

            let wheelIndex = solver.nodes.count
            solver.nodes.append(PhysicsNode(
                position: wheelPosition,
                velocity: .zero,
                mass: 28,
                visualNode: wheelNode
            ))

            solver.suspensions.append(SuspensionCorner(
                chassisNodeIndex: chassisIndex,
                wheelNodeIndex: wheelIndex,
                restLength: strutRestLength,
                minLength: 0.25,
                maxLength: 1.05,
                springRate: 42_000,
                bumpDamping: 5_200,
                reboundDamping: 3_100,
                wheelRadius: wheelRadius,
                lateralStiffness: 120_000,
                wheelVisualNode: wheelNode
            ))
        }
        return solver
    }
}
