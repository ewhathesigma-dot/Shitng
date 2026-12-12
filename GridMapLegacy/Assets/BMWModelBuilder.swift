import UIKit
import SceneKit

enum BMWModelBuilder {
    static func makeBMWNode() -> SCNNode {
        if let url = Bundle.main.url(forResource: "bmw", withExtension: "usdz")
                ?? Bundle.main.url(forResource: "bmw", withExtension: "scn"),
           let loaded = try? SCNScene(url: url, options: nil) {
            let holder = SCNNode()
            for child in loaded.rootNode.childNodes {
                holder.addChildNode(child.clone())
            }
            holder.enumerateChildNodes { node, _ in
                node.geometry?.materials.forEach { $0.lightingModel = .physicallyBased }
            }
            return holder
        }

        let car = SCNNode()
        car.name = "bmw_sedan"

        let paint = SCNMaterial()
        paint.lightingModel = .physicallyBased
        paint.diffuse.contents = UIColor(red: 0.06, green: 0.26, blue: 0.68, alpha: 1)
        paint.metalness.contents = 0.72
        paint.roughness.contents = 0.20

        let trim = SCNMaterial()
        trim.lightingModel = .physicallyBased
        trim.diffuse.contents = UIColor(white: 0.08, alpha: 1)
        trim.metalness.contents = 0.25
        trim.roughness.contents = 0.55

        let chrome = SCNMaterial()
        chrome.lightingModel = .physicallyBased
        chrome.diffuse.contents = UIColor(white: 0.88, alpha: 1)
        chrome.metalness.contents = 0.92
        chrome.roughness.contents = 0.14

        let glass = SCNMaterial()
        glass.lightingModel = .physicallyBased
        glass.diffuse.contents = UIColor(red: 0.05, green: 0.08, blue: 0.12, alpha: 0.88)
        glass.metalness.contents = 0.10
        glass.roughness.contents = 0.08
        glass.isDoubleSided = true

        let headlight = SCNMaterial()
        headlight.lightingModel = .physicallyBased
        headlight.diffuse.contents = UIColor(red: 0.92, green: 0.96, blue: 1, alpha: 1)
        headlight.emission.contents = UIColor(red: 0.75, green: 0.88, blue: 1, alpha: 1)
        headlight.roughness.contents = 0.12

        let taillight = SCNMaterial()
        taillight.lightingModel = .physicallyBased
        taillight.diffuse.contents = UIColor(red: 0.78, green: 0.05, blue: 0.08, alpha: 1)
        taillight.emission.contents = UIColor(red: 0.85, green: 0.06, blue: 0.08, alpha: 1)
        taillight.roughness.contents = 0.18

        func addBox(_ name: String, size: SCNVector3, position: SCNVector3,
                    material: SCNMaterial, chamfer: CGFloat = 0.04) {
            let node = SCNNode(geometry: SCNBox(width: CGFloat(size.x), height: CGFloat(size.y),
                                                length: CGFloat(size.z), chamferRadius: chamfer))
            node.name = name
            node.position = position
            node.geometry?.materials = [material]
            car.addChildNode(node)
        }

        addBox("M4_MainChassis", size: SCNVector3(1.88, 0.44, 4.45),
               position: SCNVector3(0, 0.58, 0), material: paint, chamfer: 0.14)
        addBox("M4_Hood", size: SCNVector3(1.78, 0.14, 1.45),
               position: SCNVector3(0, 0.78, 1.42), material: paint, chamfer: 0.06)
        addBox("M4_Trunk", size: SCNVector3(1.78, 0.14, 0.95),
               position: SCNVector3(0, 0.79, -1.68), material: paint, chamfer: 0.06)
        addBox("M4_FrontBumper", size: SCNVector3(1.90, 0.24, 0.36),
               position: SCNVector3(0, 0.44, 2.16), material: paint, chamfer: 0.08)
        addBox("M4_FrontSplitter", size: SCNVector3(1.86, 0.05, 0.32),
               position: SCNVector3(0, 0.31, 2.18), material: trim, chamfer: 0.02)
        addBox("M4_RearDiffuser", size: SCNVector3(1.82, 0.16, 0.26),
               position: SCNVector3(0, 0.36, -2.18), material: trim)

        addBox("M4_Roof", size: SCNVector3(1.44, 0.10, 1.65),
               position: SCNVector3(0, 1.26, -0.22), material: paint, chamfer: 0.05)
        addBox("M4_CabinGlass", size: SCNVector3(1.54, 0.42, 1.92),
               position: SCNVector3(0, 1.02, -0.20), material: glass, chamfer: 0.14)

        for x: Float in [-0.20, 0.20] {
            addBox("BMW_KidneyGrilleFrame", size: SCNVector3(0.34, 0.24, 0.06),
                   position: SCNVector3(x, 0.62, 2.24), material: chrome, chamfer: 0.06)
            addBox("BMW_KidneyGrilleCore", size: SCNVector3(0.26, 0.18, 0.07),
                   position: SCNVector3(x, 0.62, 2.245), material: trim, chamfer: 0.04)
        }

        for x: Float in [-0.68, 0.68] {
            let lamp = SCNNode(geometry: SCNBox(width: 0.34, height: 0.11, length: 0.06, chamferRadius: 0.03))
            lamp.name = "M4_Headlight"
            lamp.geometry?.materials = [headlight]
            lamp.position = SCNVector3(x, 0.64, 2.23)
            lamp.eulerAngles.y = x > 0 ? -0.14 : 0.14
            car.addChildNode(lamp)

            let tail = SCNNode(geometry: SCNBox(width: 0.42, height: 0.10, length: 0.06, chamferRadius: 0.03))
            tail.name = "M4_Taillight"
            tail.geometry?.materials = [taillight]
            tail.position = SCNVector3(x, 0.67, -2.23)
            car.addChildNode(tail)
        }

        for x: Float in [-1.02, 1.02] {
            addBox("M4_SideMirror", size: SCNVector3(0.22, 0.12, 0.14),
                   position: SCNVector3(x, 0.86, 0.56), material: paint)
        }
        return car
    }

    static func makeDetailedWheelNode(radius: Float = 0.38, width: Float = 0.26) -> SCNNode {
        let holder = SCNNode()
        let tireMat = SCNMaterial()
        tireMat.lightingModel = .physicallyBased
        tireMat.diffuse.contents = UIColor(white: 0.12, alpha: 1)
        tireMat.roughness.contents = 0.78
        tireMat.metalness.contents = 0.04

        let tire = SCNNode(geometry: SCNCylinder(radius: CGFloat(radius), height: CGFloat(width)))
        tire.name = "BMW_Tire"
        tire.geometry?.materials = [tireMat]
        tire.eulerAngles.z = Float.pi / 2
        holder.addChildNode(tire)

        let rimMat = SCNMaterial()
        rimMat.lightingModel = .physicallyBased
        rimMat.diffuse.contents = UIColor(white: 0.78, alpha: 1)
        rimMat.metalness.contents = 0.88
        rimMat.roughness.contents = 0.22
        let rim = SCNNode(geometry: SCNCylinder(radius: CGFloat(radius * 0.66), height: CGFloat(width + 0.02)))
        rim.name = "BMW_AlloyRim"
        rim.geometry?.materials = [rimMat]
        rim.eulerAngles.z = Float.pi / 2
        holder.addChildNode(rim)

        let caliperMat = SCNMaterial()
        caliperMat.lightingModel = .physicallyBased
        caliperMat.diffuse.contents = UIColor(red: 0.06, green: 0.35, blue: 0.85, alpha: 1)
        caliperMat.roughness.contents = 0.35
        let caliper = SCNNode(geometry: SCNBox(width: CGFloat(width * 0.55),
                                               height: CGFloat(radius * 0.28),
                                               length: CGFloat(radius * 0.22), chamferRadius: 0.02))
        caliper.name = "BMW_BrakeCaliper"
        caliper.geometry?.materials = [caliperMat]
        caliper.position = SCNVector3(0, 0, radius * 0.42)
        holder.addChildNode(caliper)
        return holder
    }
}
