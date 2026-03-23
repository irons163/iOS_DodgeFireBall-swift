import SpriteKit
import UIKit

final class ViewController: UIViewController, GameSceneDelegate {
    private var scene: GameScene?

    override func loadView() {
        view = SKView(frame: UIScreen.main.bounds)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let skView = view as? SKView else { return }
        skView.showsFPS = true
        skView.showsNodeCount = true
        skView.ignoresSiblingOrder = true

        initAndAddScene(skView)

        let gameCenterUtil = GameCenterUtil.shared
        if gameCenterUtil.isGameCenterAvailable() {
            gameCenterUtil.authenticateLocalUser(from: self)
            gameCenterUtil.submitAllSavedScores()
        }
    }

    private func initAndAddScene(_ skView: SKView) {
        let gameScene = GameScene(size: view.bounds.size)
        gameScene.scaleMode = .aspectFill
        gameScene.gameDelegate = self
        skView.presentScene(gameScene)
        scene = gameScene
    }

    func showLoseDialog(score: Int) {
        let gameOverViewController = GameOverViewController()
        gameOverViewController.modalPresentationStyle = .overCurrentContext
        gameOverViewController.score = score
        gameOverViewController.delegate = self
        present(gameOverViewController, animated: true)
    }

    func restartGame() {
        guard let skView = view as? SKView else { return }
        initAndAddScene(skView)
    }

    func showRankView() {
        GameCenterUtil.shared.showGameCenter(from: self)
    }

    override var prefersStatusBarHidden: Bool {
        true
    }
}

extension ViewController: GameOverViewControllerDelegate {
    func gameOverViewControllerDidRequestRestart(_ controller: GameOverViewController) {
        restartGame()
    }
}
