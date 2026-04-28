import SwiftUI
import SpriteKit

enum GamePhase { case start, playing, gameOver }

class GameManager: ObservableObject {
    @Published var phase: GamePhase = .start
    @Published var score: Int = 0
    @Published var bestScore: Int = UserDefaults.standard.integer(forKey: "bestScore")
    @Published var gameKey: Int = 0

    private(set) var scene: GameScene = GameScene.make()

    func startGame() {
        score = 0
        scene = GameScene.make()

        scene.onScore = { [weak self] in
            DispatchQueue.main.async { self?.score += 1 }
        }
        scene.onGameOver = { [weak self] finalScore in
            DispatchQueue.main.async {
                guard let self else { return }
                self.phase = .gameOver
                if finalScore > self.bestScore {
                    self.bestScore = finalScore
                    UserDefaults.standard.set(finalScore, forKey: "bestScore")
                }
            }
        }
        gameKey += 1
        phase = .playing
    }
}
