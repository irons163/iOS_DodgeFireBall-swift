import UIKit

protocol GameOverViewControllerDelegate: AnyObject {
    func gameOverViewControllerDidRequestRestart(_ controller: GameOverViewController)
}

final class GameOverViewController: UIViewController {
    weak var delegate: GameOverViewControllerDelegate?
    var score: Int = 0

    private let gameTimeLabel = UILabel()
    private let restartButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor.black.withAlphaComponent(0.65)

        gameTimeLabel.text = CommonUtil.timeFormatted(score)
        gameTimeLabel.font = .boldSystemFont(ofSize: 30)
        gameTimeLabel.textColor = .white
        gameTimeLabel.textAlignment = .center

        restartButton.setTitle("Restart", for: .normal)
        restartButton.titleLabel?.font = .boldSystemFont(ofSize: 22)
        restartButton.tintColor = .white
        restartButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.85)
        restartButton.layer.cornerRadius = 10
        restartButton.addTarget(self, action: #selector(restartClick), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [gameTimeLabel, restartButton])
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false

        restartButton.translatesAutoresizingMaskIntoConstraints = false
        restartButton.heightAnchor.constraint(equalToConstant: 48).isActive = true

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),
            restartButton.widthAnchor.constraint(equalToConstant: 180)
        ])
    }

    @objc private func restartClick() {
        dismiss(animated: true) { [weak self] in
            guard let self else { return }
            self.delegate?.gameOverViewControllerDidRequestRestart(self)
        }
    }
}
