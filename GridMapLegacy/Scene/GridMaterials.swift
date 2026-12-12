import SceneKit
import UIKit

enum GridMaterials {
    static func pbr(diffuse: Any, roughness: CGFloat = 0.75, metalness: CGFloat = 0) -> SCNMaterial {
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = diffuse
        material.roughness.contents = roughness
        material.metalness.contents = metalness
        return material
    }

    static func concrete() -> SCNMaterial {
        pbr(diffuse: UIColor(white: 0.38, alpha: 1), roughness: 0.92)
    }

    static func paintedMetal(color: UIColor) -> SCNMaterial {
        pbr(diffuse: color, roughness: 0.42, metalness: 0.35)
    }

    static func rubber() -> SCNMaterial {
        pbr(diffuse: UIColor(white: 0.045, alpha: 1), roughness: 0.94)
    }
}
