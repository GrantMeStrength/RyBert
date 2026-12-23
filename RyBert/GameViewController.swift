import SpriteKit
import UIKit

final class GameViewController: UIViewController {
    private let gameView = SKView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        gameView.backgroundColor = .black
        gameView.ignoresSiblingOrder = true
        gameView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gameView)
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            gameView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            gameView.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor),
            gameView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            gameView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
        ])

        guard let scene = GameScene(fileNamed: "GameScene") else {
            let error = UILabel()
            error.text = "The game board could not be loaded."
            error.textColor = .white
            error.textAlignment = .center
            error.numberOfLines = 0
            error.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(error)
            NSLayoutConstraint.activate([
                error.centerYAnchor.constraint(equalTo: safeArea.centerYAnchor),
                error.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
                error.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            ])
            return
        }
        scene.scaleMode = .aspectFit
        gameView.presentScene(scene)
    }

    func setGamePaused(_ paused: Bool) {
        gameView.isPaused = paused
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        UIDevice.current.userInterfaceIdiom == .phone ? .allButUpsideDown : .all
    }

    override var prefersStatusBarHidden: Bool { true }
}
