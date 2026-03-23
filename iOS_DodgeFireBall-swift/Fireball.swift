import SpriteKit

enum FireballType: Int, CaseIterable {
    case normal = 0
    case frozen
    case earth
}

final class Fireball: SKSpriteNode {
    var type: FireballType = .normal {
        didSet {
            switch type {
            case .normal:
                texture = SKTexture(imageNamed: "fireball")
            case .frozen:
                texture = SKTexture(imageNamed: "fireball")
            case .earth:
                texture = SKTexture(imageNamed: "fireball")
            }
        }
    }

    func randomType() {
        type = FireballType.allCases.randomElement() ?? .normal
    }
}
