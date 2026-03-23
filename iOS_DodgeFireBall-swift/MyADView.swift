import SpriteKit
import UIKit

final class MyADView: SKSpriteNode {
    private var ads: [SKTexture] = []
    private var adsURL: [String] = []
    private var adIndex = 0
    private var closeButton = SKSpriteNode(imageNamed: "btn_Close-hd")
    private var timer: Timer?

    deinit {
        timer?.invalidate()
    }

    func startAd() {
        ads = [
            SKTexture(imageNamed: "ad1.jpg"),
            SKTexture(imageNamed: "en_attack_on_gaint_cat_ad.jpg"),
            SKTexture(imageNamed: "2048_ad"),
            SKTexture(imageNamed: "Shoot_Learning_ad"),
            SKTexture(imageNamed: "cute_dudge_ad"),
            SKTexture(imageNamed: "UnlimitedCatWorld_ad"),
            SKTexture(imageNamed: "crazy_split_ad"),
            SKTexture(imageNamed: "HappyDownStages_AD")
        ]

        adsURL = [
            "http://itunes.apple.com/us/app/good-sleeper-counting-sheep/id998186214?l=zh&ls=1&mt=8",
            "http://itunes.apple.com/us/app/attack-on-giant-cat/id1000152033?l=zh&ls=1&mt=8",
            "https://itunes.apple.com/us/app/2048-chinese-zodiac/id1024333772?l=zh&ls=1&mt=8",
            "https://itunes.apple.com/us/app/shoot-learning-math/id1025414483?l=zh&ls=1&mt=8",
            "https://itunes.apple.com/us/app/cute-dodge/id1018590182?l=zh&ls=1&mt=8",
            "https://itunes.apple.com/us/app/unlimited-cat-world/id1000573724?l=zh&ls=1&mt=8",
            "https://itunes.apple.com/us/app/crazy-split/id1038958249?l=zh&ls=1&mt=8",
            "https://itunes.apple.com/us/app/adventure-happy-down-stages/id1035092790?l=zh&ls=1&mt=8"
        ]

        adIndex = 0
        texture = ads.first

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.changeAd()
        }

        closeButton.size = CGSize(width: 30, height: 30)
        closeButton.anchorPoint = .zero
        closeButton.position = CGPoint(x: size.width / 2 - closeButton.size.width, y: size.height - closeButton.size.height)
        closeButton.zPosition = 5

        if closeButton.parent == nil {
            addChild(closeButton)
        }
    }

    func changeAd() {
        guard !ads.isEmpty else { return }
        adIndex += 1
        if adIndex >= ads.count {
            adIndex = 0
        }
        texture = ads[adIndex]
    }

    func doClick() {
        guard adsURL.indices.contains(adIndex), let url = URL(string: adsURL[adIndex]) else { return }
        UIApplication.shared.open(url)
    }

    func close() {
        timer?.invalidate()
        timer = nil
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isHidden, let touch = touches.first else { return }
        let location = touch.location(in: self)

        if closeButton.contains(location) {
            isHidden = true
        } else if location.y < size.height {
            doClick()
        }
    }
}
