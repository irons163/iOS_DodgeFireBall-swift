import Foundation
import GameKit
import UIKit

final class GameCenterUtil: NSObject {
    static let shared = GameCenterUtil()

    private let leaderboardID = "com.irons.HappySpeedUp"
    private let savedScoresKey = "savedScores"

    private override init() {
        super.init()
    }

    func isGameCenterAvailable() -> Bool {
        NSClassFromString("GKLocalPlayer") != nil
    }

    func authenticateLocalUser(from viewController: UIViewController) {
        let localPlayer = GKLocalPlayer.local
        localPlayer.authenticateHandler = { [weak viewController] authVC, _ in
            if let authVC {
                viewController?.present(authVC, animated: true)
            }
        }
    }

    func showGameCenter(from viewController: UIViewController) {
        let gameCenterViewController = GKGameCenterViewController()
        gameCenterViewController.gameCenterDelegate = self
        gameCenterViewController.viewState = .leaderboards
        gameCenterViewController.leaderboardIdentifier = leaderboardID
        viewController.present(gameCenterViewController, animated: true)
    }

    func reportScore(_ score: Int) {
        guard GKLocalPlayer.local.isAuthenticated else {
            storeScoreForLater(score)
            return
        }

        GKLeaderboard.submitScore(
            score,
            context: 0,
            player: GKLocalPlayer.local,
            leaderboardIDs: [leaderboardID]
        ) { error in
            if error != nil {
                self.storeScoreForLater(score)
            }
        }
    }

    func submitAllSavedScores() {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        let scores = UserDefaults.standard.array(forKey: savedScoresKey) as? [Int] ?? []
        UserDefaults.standard.removeObject(forKey: savedScoresKey)

        for score in scores {
            reportScore(score)
        }
    }

    private func storeScoreForLater(_ score: Int) {
        var saved = UserDefaults.standard.array(forKey: savedScoresKey) as? [Int] ?? []
        saved.append(score)
        UserDefaults.standard.set(saved, forKey: savedScoresKey)
    }
}

extension GameCenterUtil: GKGameCenterControllerDelegate {
    func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}
