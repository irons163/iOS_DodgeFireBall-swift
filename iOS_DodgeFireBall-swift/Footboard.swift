import SpriteKit

final class Footboard: SKSpriteNode {
    static let noTool = 0
    static let bomb = 1
    static let cure = 2
    static let bombExplode = 3

    private(set) var which = 0
    private var animStep = 0

    private var bitmap1: SKTexture?
    private var bitmap2: SKTexture?
    private var bitmap3: SKTexture?

    var toolNum = Footboard.noTool
    var tool: ToolUtil?

    private var indexValue = 0

    static func create(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> Footboard {
        let footboard = Footboard(texture: nil)
        footboard.configure(x: x, y: y, width: width, height: height)
        return footboard
    }

    private func configure(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        position = CGPoint(x: x, y: y)
        size = CGSize(width: width, height: height)

        toolNum = Footboard.noTool

        which = Int.random(in: 0..<6)
        setWhich(which)

        let random = Int.random(in: 0..<6)
        if random == 1 || random == 2 {
            toolNum = random
        } else {
            toolNum = Footboard.noTool
        }
    }

    func setCount() {
        if which == 3 || which == 4 {
            animStep += 1
        }

        if which == 1 {
            if animStep % 3 == 0 {
                texture = SKTexture(imageNamed: "footboard_moving_left1")
                animStep += 1
            } else if animStep % 3 == 1 {
                texture = SKTexture(imageNamed: "footboard_moving_left2")
                animStep += 1
            } else {
                texture = SKTexture(imageNamed: "footboard_moving_left3")
                animStep = 0
            }
        } else if which == 2 {
            if animStep % 3 == 0 {
                texture = SKTexture(imageNamed: "footboard_moving_right1")
                animStep += 1
            } else if animStep % 3 == 1 {
                texture = SKTexture(imageNamed: "footboard_moving_right2")
                animStep += 1
            } else {
                texture = SKTexture(imageNamed: "footboard_moving_right3")
                animStep = 0
            }
        } else if which == 3 {
            if animStep < 10 {
                texture = bitmap1
            } else if animStep < 20 {
                texture = bitmap2
            } else if animStep < 28 {
                texture = bitmap3
            } else if animStep >= 30 {
                texture = nil
            }
        } else if which == 4 {
            if animStep % 10 == 0 {
                texture = bitmap1
            } else if animStep % 10 == 1 {
                texture = bitmap2
            } else if animStep % 10 == 3 {
                texture = bitmap3
            } else if animStep % 10 == 5 {
                animStep = 0
                texture = nil
            }
        }
    }

    func setWhich(_ value: Int) {
        which = value

        switch which {
        case 0:
            texture = SKTexture(imageNamed: "footboard_normal")
        case 1:
            bitmap1 = SKTexture(imageNamed: "footboard_moving_left1")
            bitmap2 = SKTexture(imageNamed: "footboard_moving_left2")
            bitmap3 = SKTexture(imageNamed: "footboard_moving_left3")
            texture = bitmap1
        case 2:
            bitmap1 = SKTexture(imageNamed: "footboard_moving_right1")
            texture = bitmap1
        case 3:
            bitmap1 = SKTexture(imageNamed: "footboard_unstable1")
            bitmap2 = SKTexture(imageNamed: "footboard_unstable2")
            bitmap3 = SKTexture(imageNamed: "footboard_unstable3")
            texture = bitmap1
        case 4:
            bitmap1 = SKTexture(imageNamed: "footboard_wood")
            bitmap2 = SKTexture(imageNamed: "footboard_wood2")
            bitmap3 = SKTexture(imageNamed: "footboard_wood3")
            texture = bitmap1
        case 5:
            texture = SKTexture(imageNamed: "footboard_spiked")
        default:
            texture = SKTexture(imageNamed: "footboard_normal")
        }
    }

    func setIndex(_ value: Int) {
        indexValue = value
    }

    func getIndex() -> Int {
        indexValue
    }

    override var position: CGPoint {
        didSet {
            guard let tool else { return }
            let x = position.x + size.width / 2 - tool.size.width / 2
            tool.position = CGPoint(x: x, y: position.y)
        }
    }
}
