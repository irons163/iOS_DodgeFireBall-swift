import Foundation

final class BrickMaxConfig {
    static let shared = BrickMaxConfig()

    var spikeMax = 1
    var woodMax = 1
    var unstableMax = 1
    var leftSlideMax = 2
    var rightSlideMax = 2
    var normalMax = 2

    var spikeMin = 1
    var woodMin = 1
    var unstableMin = 1
    var leftSlideMin = 0
    var rightSlideMin = 0
    var normalMin = 0

    var level2BrickTwiceMax = 6
    var level2BrickToolMax = 7
    var level2BrickBallLevelUpMax = 5

    var level3BrickThreeMax = 4
    var level3BrickIronMax = 2
    var level3BrickToolMax = 5
    var level3BrickBallLevelUpMax = 5

    var level4BrickTwiceMax = 3
    var level4BrickThreeMax = 3
    var level4BrickTimeMax = 3
    var level4BrickToolMax = 4
    var level4BrickBallLevelUpMax = 3

    var level5BrickTwiceMax = 3
    var level5BrickThreeMax = 3
    var level5BrickIronMax = 2
    var level5BrickTimeMax = 2
    var level5BrickToolMax = 3
    var level5BrickBallLevelUpMax = 3

    private var bricksMax = Array(repeating: 0, count: 6)
    private var bricksMin = Array(repeating: 0, count: 6)

    private(set) var brickMaxConfigEnable = false

    private init() {
        initMaxMin()
    }

    func setBrickMaxConfigEnable(_ enabled: Bool, playGameLevel: Int) {
        brickMaxConfigEnable = enabled
        if playGameLevel == 0 {
            brickMaxConfigEnable = false
        }
        setBrickMax(by: playGameLevel)
    }

    func setBrickMax(by playGameLevel: Int) {
        switch playGameLevel {
        case 1:
            _ = level2BrickTwiceMax
            _ = level2BrickToolMax
            _ = level2BrickBallLevelUpMax
        case 2:
            _ = level3BrickThreeMax
            _ = level3BrickIronMax
            _ = level3BrickToolMax
            _ = level3BrickBallLevelUpMax
        case 3:
            _ = level4BrickTwiceMax
            _ = level4BrickThreeMax
            _ = level4BrickTimeMax
            _ = level4BrickToolMax
            _ = level4BrickBallLevelUpMax
        case 4:
            _ = level5BrickTwiceMax
            _ = level5BrickThreeMax
            _ = level5BrickIronMax
            _ = level5BrickTimeMax
            _ = level5BrickToolMax
            _ = level5BrickBallLevelUpMax
        default:
            break
        }

        bricksMax[0] = normalMax
        bricksMax[1] = leftSlideMax
        bricksMax[2] = rightSlideMax
        bricksMax[3] = unstableMax
        bricksMax[4] = woodMax
        bricksMax[5] = spikeMax

        bricksMin[0] = normalMin
        bricksMin[1] = leftSlideMin
        bricksMin[2] = rightSlideMin
        bricksMin[3] = unstableMin
        bricksMin[4] = woodMin
        bricksMin[5] = spikeMin
    }

    func reset() {
        initMaxMin()
        setBrickMax(by: 1)
    }

    func isBrickOverMin(_ whichBrickType: Int) -> Bool {
        guard bricksMin.indices.contains(whichBrickType) else { return true }
        if bricksMin[whichBrickType] - 1 < 0 {
            return true
        }
        bricksMin[whichBrickType] -= 1
        bricksMax[whichBrickType] -= 1
        return false
    }

    func isBrickOverMax(_ whichBrickType: Int) -> Bool {
        guard bricksMax.indices.contains(whichBrickType) else { return true }
        if bricksMax[whichBrickType] - 1 < 0 {
            return true
        }
        bricksMin[whichBrickType] -= 1
        bricksMax[whichBrickType] -= 1
        return false
    }

    func isBrickAllArriveMin() -> Bool {
        bricksMin.allSatisfy { $0 <= 0 }
    }

    private func initMaxMin() {
        spikeMax = 1
        woodMax = 1
        unstableMax = 1
        leftSlideMax = 2
        rightSlideMax = 2
        normalMax = 2

        spikeMin = 1
        woodMin = 1
        unstableMin = 1
        leftSlideMin = 0
        rightSlideMin = 0
        normalMin = 0

        level2BrickTwiceMax = 6
        level2BrickToolMax = 7
        level2BrickBallLevelUpMax = 5

        level3BrickThreeMax = 4
        level3BrickIronMax = 2
        level3BrickToolMax = 5
        level3BrickBallLevelUpMax = 5

        level4BrickTwiceMax = 3
        level4BrickThreeMax = 3
        level4BrickTimeMax = 3
        level4BrickToolMax = 4
        level4BrickBallLevelUpMax = 3

        level5BrickTwiceMax = 3
        level5BrickThreeMax = 3
        level5BrickIronMax = 2
        level5BrickTimeMax = 2
        level5BrickToolMax = 3
        level5BrickBallLevelUpMax = 3

        brickMaxConfigEnable = false
    }
}
