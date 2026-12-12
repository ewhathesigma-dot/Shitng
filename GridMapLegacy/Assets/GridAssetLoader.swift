import Foundation
import SceneKit
import GLTFSceneKit

enum GridAssetLoader {
    static func loadGLB(named name: String, subdirectory: String = "Models") -> SCNNode? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "glb",
                                        subdirectory: "GridMapLegacy/Assets/\(subdirectory)") else {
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
                geometry.materials.forEach { $0.lightingModel = .physicallyBased }
            }
            return wrapper
        } catch {
            print("GLB load failed for \(name): \(error)")
            return nil
        }
    }
}
