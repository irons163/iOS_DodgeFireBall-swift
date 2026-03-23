import SpriteKit
import UIKit

protocol GameSceneDelegate: AnyObject {
    func showLoseDialog(score: Int)
    func showRankView()
}

final class GameScene: SKScene {
    weak var gameDelegate: GameSceneDelegate?

    var lastSpawnTimeInterval: TimeInterval = 0
    var lastUpdateTimeInterval: TimeInterval = 0
    var lastSpawnMoveTimeInterval: TimeInterval = 0
    var lastSpawnCreateFootboardTimeInterval: TimeInterval = 0
    var lastSpawnCreateForeballTimeInterval: TimeInterval = 0

    var hpBar = SKSpriteNode(imageNamed: "hp_bar")

    private let defaultHp = 20
    private let moveDistance: CGFloat = 8
    private let footboardSpeed: CGFloat = 3
    private let smoothDeviation: CGFloat = 1
    private let backgroundLayerZPosition: CGFloat = -3
    private let downSpeed: CGFloat = 20

    private lazy var sliderSpeed: CGFloat = footboardSpeed / 2.5

    private enum Key {
        case stay
        case left
        case right
    }

    private var walkCount = 0
    private var key: Key = .stay

    private var player = SKSpriteNode()
    private var leftKey = SKSpriteNode()
    private var rightKey = SKSpriteNode()
    private var rankButton = SKSpriteNode(imageNamed: "btnL_GameCenter-hd")
    private var musicButton = SKSpriteNode(imageNamed: "btn_Music-hd")
    private var musicButtonTextures: [SKTexture] = []

    private var myAdView = MyADView(texture: nil)

    private var playerTextures: [SKTexture] = []
    private var playerSize = CGSize.zero

    private var fireballs: [Fireball] = []
    private var footboardsByLines: [[Footboard]] = []

    private var isGameRun = false
    private var gameTime = 0
    private var gameTimeLabel = SKLabelNode(fontNamed: "Chalkduster")

    private var redNode = SKSpriteNode()
    private var toolExplodingUtil: ToolUtil?

    private var catMaxHp = 20
    private var catCurrentHp = 20
    private var isStandOnFootboard = true

    private var scoreIndex = 0

    private var gameTimer: Timer?

    deinit {
        gameTimer?.invalidate()
    }

    override func didMove(to view: SKView) {
        isGameRun = true
        catMaxHp = defaultHp
        catCurrentHp = defaultHp
        isStandOnFootboard = true
        backgroundColor = .white

        initPlayerTexture()
        initGameTimeTextLabel()

        fireballs.removeAll()
        footboardsByLines.removeAll()

        leftKey = SKSpriteNode(imageNamed: "left_keyboard_btn")
        leftKey.size = CGSize(width: 50, height: 50)
        leftKey.position = CGPoint(x: 0, y: 0)
        leftKey.anchorPoint = .zero

        rightKey = SKSpriteNode(imageNamed: "right_keyboard_btn")
        rightKey.size = CGSize(width: 50, height: 50)
        rightKey.position = CGPoint(x: frame.width - rightKey.size.width, y: 0)
        rightKey.anchorPoint = .zero

        player = SKSpriteNode(texture: playerTextures[0])
        player.size = playerSize
        player.position = CGPoint(x: 150, y: 280)
        player.anchorPoint = .zero

        addChild(leftKey)
        addChild(rightKey)
        addChild(player)

        let hpFrame = SKSpriteNode(imageNamed: "hp_frame")
        hpFrame.size = CGSize(width: frame.width, height: 42)
        hpFrame.position = CGPoint(
            x: frame.midX,
            y: frame.maxY - hpFrame.size.height / 2 - 45
        )
        hpFrame.zPosition = backgroundLayerZPosition

        hpBar = SKSpriteNode(imageNamed: "hp_bar")
        hpBar.zPosition = backgroundLayerZPosition
        changeCatHpBar()

        addChild(hpFrame)
        addChild(hpBar)

        createFootboard()

        redNode = SKSpriteNode(color: .red, size: frame.size)
        redNode.anchorPoint = .zero
        redNode.isHidden = true
        addChild(redNode)

        rankButton.size = CGSize(width: 42, height: 42)
        rankButton.anchorPoint = .zero
        rankButton.position = CGPoint(x: frame.width - rankButton.size.width, y: frame.height / 2)
        rankButton.zPosition = 1
        addChild(rankButton)

        musicButtonTextures = [
            SKTexture(imageNamed: "btn_Music-hd"),
            SKTexture(imageNamed: "btn_Music_Select-hd")
        ]
        musicButton.size = CGSize(width: 42, height: 42)
        musicButton.anchorPoint = .zero
        musicButton.position = CGPoint(x: frame.width - musicButton.size.width, y: frame.height / 2 - 42)
        musicButton.zPosition = 1
        addChild(musicButton)

        let musics = ["am_white.mp3", "biai.mp3", "cafe.mp3", "deformation.mp3"]
        if let randomMusic = musics.randomElement() {
            MyUtils.preparePlayBackgroundMusic(randomMusic)
        }

        let isPlayMusic = UserDefaults.standard.object(forKey: "isPlayMusic") as? Bool ?? true
        if isPlayMusic {
            MyUtils.backgroundMusicPlayerPlay()
            musicButton.texture = musicButtonTextures[0]
        } else {
            MyUtils.backgroundMusicPlayerPause()
            musicButton.texture = musicButtonTextures[1]
        }

        myAdView = MyADView(texture: nil)
        myAdView.size = CGSize(width: frame.width, height: frame.width / 5.0)
        myAdView.position = CGPoint(x: frame.width / 2, y: 0)
        myAdView.anchorPoint = CGPoint(x: 0.5, y: 0)
        myAdView.zPosition = 1
        myAdView.startAd()
        addChild(myAdView)

        initGameTimer()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        myAdView.touchesBegan(touches, with: event)

        for touch in touches {
            let location = touch.location(in: self)

            if leftKey.calculateAccumulatedFrame().contains(location) {
                key = .left
            } else if rightKey.calculateAccumulatedFrame().contains(location) {
                key = .right
            } else if rankButton.calculateAccumulatedFrame().contains(location) {
                gameDelegate?.showRankView()
            } else if musicButton.calculateAccumulatedFrame().contains(location) {
                toggleMusicButton()
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if key == .left {
            player.texture = playerTextures[0]
        } else if key == .right {
            player.texture = playerTextures[1]
        }
        key = .stay
    }

    override func update(_ currentTime: TimeInterval) {
        guard isGameRun else { return }

        var timeSinceLast = currentTime - lastUpdateTimeInterval
        lastUpdateTimeInterval = currentTime

        if timeSinceLast > 1 {
            timeSinceLast = 1.0 / 60.0
            lastUpdateTimeInterval = currentTime
        }

        updateWithTimeSinceLastUpdate(timeSinceLast)
    }

    private func initGameTimeTextLabel() {
        gameTimeLabel.text = "00:00:00"
        gameTimeLabel.fontSize = 20
        gameTimeLabel.fontColor = UIColor(red: 0.15, green: 0.15, blue: 0.3, alpha: 1.0)
        gameTimeLabel.position = CGPoint(
            x: gameTimeLabel.frame.size.width / 2,
            y: frame.size.height - 100 - gameTimeLabel.frame.size.height
        )
        addChild(gameTimeLabel)
    }

    private func initPlayerTexture() {
        playerTextures = [
            SKTexture(imageNamed: "player_girl_left02"),
            SKTexture(imageNamed: "player_girl_right02"),
            SKTexture(imageNamed: "player_girl_left01"),
            SKTexture(imageNamed: "player_girl_left02"),
            SKTexture(imageNamed: "player_girl_left03"),
            SKTexture(imageNamed: "player_girl_right01"),
            SKTexture(imageNamed: "player_girl_right02"),
            SKTexture(imageNamed: "player_girl_right03"),
            SKTexture(imageNamed: "player_girl_injure_left"),
            SKTexture(imageNamed: "player_girl_injure_right")
        ]

        let rawSize = playerTextures[0].size()
        playerSize = CGSize(width: rawSize.width / 2.5, height: rawSize.height / 2.5)
    }

    private func changeCatHpBar() {
        let hpBarWidth = frame.size.width / (CGFloat(catMaxHp) / CGFloat(max(catCurrentHp, 1)))
        hpBar.size = CGSize(width: hpBarWidth, height: 42)
        hpBar.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        let hpBarOffsetX = frame.size.width / 10 - hpBarWidth / 10
        hpBar.position = CGPoint(
            x: frame.minX + hpBarWidth / 2 + hpBarOffsetX,
            y: frame.maxY - hpBar.size.height / 2 - 45
        )
    }

    private func initGameTimer() {
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.countGameTime()
        }
    }

    private func countGameTime() {
        guard isGameRun else { return }
        gameTime += 1
        setGameTimeNodeText()
    }

    private func setGameTimeNodeText() {
        gameTimeLabel.text = CommonUtil.timeFormatted(gameTime)
        gameTimeLabel.position = CGPoint(
            x: gameTimeLabel.frame.size.width / 2,
            y: frame.size.height - 100 - gameTimeLabel.frame.size.height
        )
    }

    private func setIndexScore(_ index: Int) {
        scoreIndex = index
        gameTimeLabel.text = "\(index)"
    }

    private func beHited() {
        endGame()
    }

    private func endGame() {
        guard isGameRun else { return }
        isGameRun = false
        gameTimer?.invalidate()
        MyUtils.backgroundMusicPlayerPause()
        myAdView.close()
        GameCenterUtil.shared.reportScore(scoreIndex)
        gameDelegate?.showLoseDialog(score: scoreIndex)
    }

    private func checkPlayerMovedTexture(_ key: Key) {
        switch key {
        case .left:
            if player.position.x - moveDistance < 0 {
                player.position = CGPoint(x: 0, y: player.position.y)
            } else {
                player.position = CGPoint(x: player.position.x - moveDistance, y: player.position.y)
            }

            let texture: SKTexture
            if walkCount % 2 == 0 {
                texture = playerTextures[3]
            } else if walkCount % 3 == 0 {
                texture = playerTextures[2]
            } else {
                texture = playerTextures[4]
            }
            player.texture = texture
            walkCount += 1

        case .right:
            if player.position.x + moveDistance > frame.size.width - player.size.width {
                player.position = CGPoint(x: frame.size.width - player.size.width, y: player.position.y)
            } else {
                player.position = CGPoint(x: player.position.x + moveDistance, y: player.position.y)
            }

            let texture: SKTexture
            if walkCount % 2 == 0 {
                texture = playerTextures[6]
            } else if walkCount % 3 == 0 {
                texture = playerTextures[5]
            } else {
                texture = playerTextures[7]
            }
            player.texture = texture
            walkCount += 1

        case .stay:
            break
        }
    }

    private func createFootboard() {
        var footboardsLine: [Footboard] = []
        var tempFootboardsLine: [Footboard] = []
        var usedColumns: [Int] = []

        let brickMaxConfig = BrickMaxConfig.shared
        brickMaxConfig.setBrickMaxConfigEnable(true, playGameLevel: 1)

        for i in 0..<6 {
            var column: Int
            repeat {
                column = Int.random(in: 0..<5)
            } while usedColumns.contains(column)

            if brickMaxConfig.brickMaxConfigEnable && brickMaxConfig.isBrickOverMin(i) {
                continue
            }

            let footboard = Footboard.create(
                x: CGFloat(column) * (frame.size.width / 5.0),
                y: 0,
                width: frame.size.width / 5.0,
                height: 30
            )
            footboard.setWhich(i)
            footboard.anchorPoint = CGPoint(x: 0, y: 1)

            addChild(footboard)
            tempFootboardsLine.append(footboard)
            usedColumns.append(column)
        }

        let limit = usedColumns.count
        for _ in 0..<(5 - limit) {
            if usedColumns.count == 5 {
                break
            }

            var column: Int
            repeat {
                column = Int.random(in: 0..<5)
            } while usedColumns.contains(column)

            let footboard = Footboard.create(
                x: CGFloat(column) * (frame.size.width / 5.0),
                y: 0,
                width: frame.size.width / 5.0,
                height: 30
            )
            footboard.anchorPoint = CGPoint(x: 0, y: 1)

            if brickMaxConfig.brickMaxConfigEnable && brickMaxConfig.isBrickOverMax(footboard.which) {
                continue
            }

            addChild(footboard)
            tempFootboardsLine.append(footboard)
            usedColumns.append(column)
        }

        var newIndex = 0
        if !footboardsByLines.isEmpty {
            for i in stride(from: footboardsByLines.count - 1, through: 0, by: -1) {
                let previousIndex = footboardsByLines[i].first?.getIndex() ?? 0
                let increase = footboardsByLines.count - i
                newIndex = increase + previousIndex
            }
        }

        for i in 0..<5 {
            if let idx = usedColumns.firstIndex(of: i), idx < tempFootboardsLine.count {
                let board = tempFootboardsLine[idx]
                board.setIndex(newIndex)
                footboardsLine.append(board)
            }
        }

        footboardsByLines.append(footboardsLine)
        brickMaxConfig.reset()
    }

    private func moveFootboard() {
        for line in footboardsByLines {
            for board in line {
                board.position = CGPoint(x: board.position.x, y: board.position.y + footboardSpeed)
                if board.which == 1 || board.which == 2 {
                    board.setCount()
                }
            }
        }
    }

    private func clearFootboard() {
        var fireballsWillClear: [Fireball] = []

        for lineIndex in stride(from: footboardsByLines.count - 1, through: 0, by: -1) {
            var remaining: [Footboard] = []

            for board in footboardsByLines[lineIndex] {
                if board.position.y > frame.size.height {
                    board.removeFromParent()
                    board.tool?.removeFromParent()
                    continue
                }

                var hit = false
                for fireball in fireballs {
                    if fireball.calculateAccumulatedFrame().intersects(board.calculateAccumulatedFrame()) {
                        switch fireball.type {
                        case .normal:
                            board.removeFromParent()
                            board.tool?.removeFromParent()
                            fireballsWillClear.append(fireball)
                            hit = true
                        case .frozen, .earth:
                            board.tool?.removeFromParent()
                            fireballsWillClear.append(fireball)
                        }
                        break
                    }
                }

                if !hit {
                    remaining.append(board)
                }
            }

            if remaining.isEmpty {
                footboardsByLines.remove(at: lineIndex)
            } else {
                footboardsByLines[lineIndex] = remaining
            }
        }

        clearFireballAfterHitFootboard(fireballsWillClear)
    }

    private func clearFireballAfterHitFootboard(_ fireballsToClear: [Fireball]) {
        let ids = Set(fireballsToClear.map { ObjectIdentifier($0) })
        fireballs.removeAll { fireball in
            if ids.contains(ObjectIdentifier(fireball)) {
                fireball.removeFromParent()
                return true
            }
            return false
        }
    }

    private func checkFootboard() {
        for line in footboardsByLines {
            for board in line {
                var tool = board.tool

                if tool == nil {
                    if board.toolNum == Footboard.bomb {
                        let toolNode = ToolUtil(texture: nil)
                        toolNode.setToolUtil(
                            x: board.position.x + board.size.width / 2,
                            y: board.position.y,
                            type: Footboard.bomb
                        )
                        toolNode.anchorPoint = .zero
                        tool = toolNode
                    } else if board.toolNum == Footboard.cure {
                        let toolNode = ToolUtil(texture: nil)
                        toolNode.setToolUtil(
                            x: board.position.x + board.size.width / 2,
                            y: board.position.y,
                            type: Footboard.cure
                        )
                        toolNode.anchorPoint = .zero
                        tool = toolNode
                    }

                    if let tool {
                        board.tool = tool
                        tool.zPosition = 1
                        addChild(tool)
                    }
                }

                if board.toolNum == Footboard.bombExplode, let explosion = toolExplodingUtil {
                    if explosion.isExploding {
                        checkPlayerInjure()
                    } else {
                        explosion.removeFromParent()
                        toolExplodingUtil = nil
                        board.toolNum = Footboard.noTool
                        board.tool = nil
                    }
                }
            }
        }
    }

    private func checkPlayerInjure() {
        if key == .left {
            player.texture = playerTextures[8]
        } else {
            player.texture = playerTextures[9]
        }
    }

    private func toggleMusicButton() {
        if MyUtils.isBackgroundMusicPlayerPlaying() {
            MyUtils.backgroundMusicPlayerPause()
            musicButton.texture = musicButtonTextures[1]
            UserDefaults.standard.set(false, forKey: "isPlayMusic")
        } else {
            MyUtils.backgroundMusicPlayerPlay()
            musicButton.texture = musicButtonTextures[0]
            UserDefaults.standard.set(true, forKey: "isPlayMusic")
        }
    }

    private func updateWithTimeSinceLastUpdate(_ timeSinceLast: TimeInterval) {
        lastSpawnTimeInterval += timeSinceLast
        lastSpawnMoveTimeInterval += timeSinceLast
        lastSpawnCreateFootboardTimeInterval += timeSinceLast
        lastSpawnCreateForeballTimeInterval += timeSinceLast

        redNode.isHidden = true

        if lastSpawnTimeInterval > 0.1 {
            lastSpawnTimeInterval = 0

            for fireball in fireballs where fireball.calculateAccumulatedFrame().contains(player.calculateAccumulatedFrame()) {
                beHited()
                break
            }

            isStandOnFootboard = false
            var stoodBoard: Footboard?

            for line in footboardsByLines {
                for board in line {
                    let boardWidth = board.frame.size.width
                    let b1 = board.position.x < player.position.x + player.size.width - smoothDeviation * 4
                    let b2 = board.position.x + boardWidth > player.position.x + smoothDeviation * 4
                    let b3 = board.position.y <= player.position.y + 1
                    let b4 = board.position.y > player.position.y - downSpeed - footboardSpeed

                    if b1 && b2 && b3 && b4 {
                        isStandOnFootboard = true
                        stoodBoard = board
                        setIndexScore(board.getIndex())
                        break
                    }
                }
                if stoodBoard != nil {
                    break
                }
            }

            moveFootboard()

            if let stoodBoard {
                player.position = CGPoint(x: player.position.x, y: stoodBoard.position.y)
            } else {
                player.position = CGPoint(x: player.position.x, y: player.position.y - downSpeed)
            }

            if let stoodBoard {
                if let tool = stoodBoard.tool,
                   tool.toolX < player.position.x + player.size.width - smoothDeviation * 4,
                   tool.toolX + CGFloat(tool.toolWidth) > player.position.x + smoothDeviation * 4,
                   stoodBoard.toolNum != Footboard.bombExplode {
                    if stoodBoard.toolNum == Footboard.bomb {
                        stoodBoard.toolNum = Footboard.bombExplode
                        stoodBoard.tool = nil
                        tool.removeFromParent()

                        let explosion = ToolUtil(texture: nil)
                        explosion.setToolUtil(
                            x: stoodBoard.position.x + stoodBoard.size.width / 2,
                            y: stoodBoard.position.y,
                            type: Footboard.bombExplode
                        )
                        addChild(explosion)
                        stoodBoard.tool = explosion
                        toolExplodingUtil = explosion

                        catCurrentHp -= 1
                        changeCatHpBar()
                        redNode.isHidden = false
                    } else if stoodBoard.toolNum == Footboard.cure {
                        catCurrentHp += 1
                        changeCatHpBar()
                        stoodBoard.toolNum = Footboard.noTool
                        stoodBoard.tool = nil
                        tool.removeFromParent()
                    }
                }

                if stoodBoard.which == 1 {
                    if player.position.x - sliderSpeed < 0 {
                        player.position = CGPoint(x: 0, y: player.position.y)
                    } else {
                        player.position = CGPoint(x: player.position.x - sliderSpeed, y: player.position.y)
                        stoodBoard.setCount()
                    }
                } else if stoodBoard.which == 2 {
                    if player.position.x + sliderSpeed > frame.size.width - player.size.width {
                        player.position = CGPoint(x: frame.size.width - player.size.width, y: player.position.y)
                    } else {
                        player.position = CGPoint(x: player.position.x + sliderSpeed, y: player.position.y)
                        stoodBoard.setCount()
                    }
                } else if stoodBoard.which == 5 {
                    catCurrentHp -= 1
                    changeCatHpBar()
                    redNode.isHidden = false
                    checkPlayerInjure()
                    stoodBoard.texture = nil
                } else {
                    stoodBoard.setCount()
                }

                if stoodBoard.texture == nil {
                    for lineIndex in 0..<footboardsByLines.count {
                        if let boardIndex = footboardsByLines[lineIndex].firstIndex(where: { $0 === stoodBoard }) {
                            footboardsByLines[lineIndex].remove(at: boardIndex)
                            stoodBoard.removeFromParent()
                            stoodBoard.tool?.removeFromParent()
                            break
                        }
                    }
                }
            }

            checkPlayerMovedTexture(key)

            if catCurrentHp <= 0 || player.position.y + player.size.height < 0 {
                redNode.isHidden = false
                endGame()
            }
        }

        if lastSpawnMoveTimeInterval > 0.1 {
            lastSpawnMoveTimeInterval = 0
            clearFootboard()
        }

        if lastSpawnCreateFootboardTimeInterval > 3.0 {
            lastSpawnCreateFootboardTimeInterval = 0
            createFootboard()
            checkFootboard()
        }

        if lastSpawnCreateForeballTimeInterval > 2.5 {
            lastSpawnCreateForeballTimeInterval = 0

            let fireball = Fireball(imageNamed: "fireball")
            fireball.size = CGSize(width: 50, height: 50)
            fireball.randomType()
            fireball.anchorPoint = .zero

            let maxX = max(Int(frame.size.width - fireball.size.width), 1)
            let randomX = CGFloat(Int.random(in: 0..<maxX))
            fireball.position = CGPoint(x: randomX, y: frame.size.height)

            addChild(fireball)
            fireballs.append(fireball)

            let move = SKAction.moveTo(y: 0, duration: 1.5)
            let end = SKAction.run { [weak self, weak fireball] in
                guard let self, let fireball else { return }
                fireball.removeFromParent()
                self.fireballs.removeAll { $0 === fireball }
            }
            fireball.run(SKAction.sequence([move, end]))
        }
    }
}
