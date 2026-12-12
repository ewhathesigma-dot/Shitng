import Foundation
import SceneKit
import GLTFSceneKit

enum GridAssetLoader {
    static func loadGLB(named name: String, subdirectory: String = "Models") -> SCNNode? {
        let candidates = [
            Bundle.main.url(forResource: name, withExtension: "glb", subdirectory: subdirectory),
            Bundle.main.url(forResource: name, withExtension: "glb", subdirectory: "GridMapLegacy/Assets/\(subdirectory)"),
            Bundle.main.url(forResource: name, withExtension: "glb")
        ]
        guard let url = candidates.compactMap({ $0 }).first else {
            print("Missing bundled GLB: \(name).glb")
            return nil
        }

        do {
            let source = GLTFSceneSource(url: url, options: nil)
            let scene = try source.scene()
            let wrapper = SCNNode()
            scene.rootNode.childNodes.forEach { wrapper.addChildNode($0.clone()) }

            wrapper.enumerateChildNodes { node, _ in
                guard let geometry = node.geometry else { return }
                geometry.materials.forEach {
                    $0.lightingModel = .physicallyBased
                    if $0.roughness.contents == nil { $0.roughness.contents = 0.32 }
                    if $0.metalness.contents == nil { $0.metalness.contents = 0.18 }
                }
            }

            // Normalize arbitrary source units to a roughly 4.8 m G82 coupe length.
            let bounds = wrapper.boundingBox
            let minPoint = bounds.min
            let maxPoint = bounds.max
            let sizeX = maxPoint.x - minPoint.x
            let sizeY = maxPoint.y - minPoint.y
            let sizeZ = maxPoint.z - minPoint.z
            let longestPlanarDimension = max(sizeX, sizeZ)
            guard longestPlanarDimension > 0.001, sizeY > 0.001 else {
                print("BMW GLB has invalid bounds")
                return wrapper
            }

            let scale = 4.8 / longestPlanarDimension
            wrapper.pivot = SCNMatrix4MakeTranslation(
                (minPoint.x + maxPoint.x) * 0.5,
                minPoint.y,
                (minPoint.z + maxPoint.z) * 0.5
            )
            wrapper.scale = SCNVector3(scale, scale, scale)
            print("Loaded BMW M4 GLB: \(url.lastPathComponent), normalized scale \(scale)")
            return wrapper
        } catch {
            print("GLB load failed for \(name): \(error)")
            return nil
        }
    }
}
