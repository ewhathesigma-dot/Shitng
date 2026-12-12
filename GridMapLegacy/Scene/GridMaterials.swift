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

    static func asphalt() -> SCNMaterial {
        pbr(diffuse: UIColor(red: 0.105, green: 0.12, blue: 0.14, alpha: 1), roughness: 0.96)
    }

    static func grass() -> SCNMaterial {
        pbr(diffuse: UIColor(red: 0.19, green: 0.31, blue: 0.17, alpha: 1), roughness: 1)
    }

    static func gridLine() -> SCNMaterial {
        pbr(diffuse: UIColor(red: 0.23, green: 0.27, blue: 0.28, alpha: 1), roughness: 0.9)
    }

    static func roadPaint() -> SCNMaterial {
        pbr(diffuse: UIColor(white: 0.88, alpha: 1), roughness: 0.7)
    }

    static func safetyYellow() -> SCNMaterial {
        pbr(diffuse: UIColor(red: 0.95, green: 0.68, blue: 0.08, alpha: 1), roughness: 0.58)
    }

    static func paintedMetal(color: UIColor) -> SCNMaterial {
        pbr(diffuse: color, roughness: 0.42, metalness: 0.35)
    }

    static func rubber() -> SCNMaterial {
        pbr(diffuse: UIColor(white: 0.045, alpha: 1), roughness: 0.94)
    }
}
