import SpriteKit

final class ToolUtil: SKSpriteNode {
    private(set) var isExploding = false
    private(set) var toolWidth: Int = 30

    private var bombExplodeTimer: Timer?

    deinit {
        bombExplodeTimer?.invalidate()
    }

    func setToolUtil(x: CGFloat, y: CGFloat, type: Int) {
        let texture: SKTexture
        if type == Footboard.bomb {
            texture = SKTexture(imageNamed: "bomb")
        } else if type == Footboard.bombExplode {
            texture = SKTexture(imageNamed: "bomb_explosion")
            bombExplodeTimer?.invalidate()
            isExploding = true
            bombExplodeTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: false) { [weak self] _ in
                self?.isExploding = false
            }
        } else {
            texture = SKTexture(imageNamed: "cure")
        }

        let width = CGFloat(toolWidth)
        let toolX = x - width / 2
        self.texture = texture
        size = CGSize(width: width, height: width)
        position = CGPoint(x: toolX, y: y)
        anchorPoint = .zero
    }

    var toolX: CGFloat {
        position.x
    }
}
