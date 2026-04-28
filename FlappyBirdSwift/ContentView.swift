import SwiftUI
import SpriteKit

struct ContentView: View {
    @StateObject private var manager = GameManager()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Game canvas — always present while playing or on game over
            if manager.phase != .start {
                SpriteView(scene: manager.scene)
                    .ignoresSafeArea()
                    .id(manager.gameKey) // recreate on each new game
            }

            switch manager.phase {
            case .start:
                StartView(bestScore: manager.bestScore, onStart: manager.startGame)

            case .playing:
                VStack {
                    Text("\(manager.score)")
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 3)
                        .padding(.top, 60)
                    Spacer()
                }
                .allowsHitTesting(false)

            case .gameOver:
                GameOverView(
                    score: manager.score,
                    bestScore: max(manager.score, manager.bestScore),
                    onRestart: manager.startGame
                )
            }
        }
    }
}
