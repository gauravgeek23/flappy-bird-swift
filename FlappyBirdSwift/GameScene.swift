import SpriteKit
import AVFoundation

class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Tuning constants
    private enum C {
        static let groundH:       CGFloat = 80
        static let pipeW:         CGFloat = 65
        static let pipeGap:       CGFloat = 200
        static let capH:          CGFloat = 24
        static let capExtra:      CGFloat = 7
        static let birdSize               = CGSize(width: 54, height: 54)
        static let jumpImpulse:   CGFloat = 380
        static let basePipeSpeed: CGFloat = 145   // pts/sec
        static let speedPerPoint: CGFloat = 3     // difficulty ramp
        static let maxSpeedBonus: CGFloat = 80
        static let spawnInterval: TimeInterval = 1.8
    }

    // MARK: - Callbacks to SwiftUI
    var onScore:    (() -> Void)?
    var onGameOver: ((Int) -> Void)?

    // MARK: - State
    private var bird: SKSpriteNode!
    private var isGameOver  = false
    private var physicsLive = false   // false until first tap
    private var score       = 0

    // MARK: - Audio
    private var flapPlayer: AVAudioPlayer?
    private var hitPlayer:  AVAudioPlayer?

    // MARK: - Factory
    static func make() -> GameScene {
        let s = GameScene(size: CGSize(width: 1, height: 1))
        s.scaleMode = .resizeFill
        return s
    }

    // MARK: - Lifecycle
    override func didMove(to view: SKView) {
        physicsWorld.gravity   = CGVector(dx: 0, dy: -10)
        physicsWorld.contactDelegate = self
        setupBackground()
        setupGround()
        setupBird()
        loadSounds()
    }

    // MARK: - Scene setup

    private func setupBackground() {
        backgroundColor = SKColor(red: 0.44, green: 0.77, blue: 0.81, alpha: 1)
        let clouds: [(x: CGFloat, y: CGFloat, sc: CGFloat, dur: Double)] = [
            (0.12, 0.78, 1.00, 20), (0.45, 0.70, 0.75, 25),
            (0.72, 0.80, 0.85, 18), (0.88, 0.65, 0.65, 22),
        ]
        for c in clouds {
            let node = makeCloud(scale: c.sc)
            node.position = CGPoint(x: size.width * c.x, y: size.height * c.y)
            addChild(node)
            let move  = SKAction.moveBy(x: -(size.width + 150), y: 0, duration: c.dur)
            let reset = SKAction.move(to: CGPoint(x: size.width + 60, y: node.position.y), duration: 0)
            node.run(SKAction.repeatForever(SKAction.sequence([move, reset])))
        }
    }

    private func makeCloud(scale: CGFloat) -> SKNode {
        let node = SKNode(); node.zPosition = 0
        for (x, y, w, h): (CGFloat, CGFloat, CGFloat, CGFloat) in
            [(0, 6, 65, 38), (-28, 0, 48, 32), (28, 0, 48, 32)] {
            let s = SKShapeNode(ellipseOf: CGSize(width: w * scale, height: h * scale))
            s.fillColor = SKColor(white: 1, alpha: 0.85); s.strokeColor = .clear
            s.position = CGPoint(x: x * scale, y: y * scale)
            node.addChild(s)
        }
        return node
    }

    private func setupGround() {
        let gNode = SKSpriteNode(
            color: SKColor(red: 0.87, green: 0.72, blue: 0.53, alpha: 1),
            size: CGSize(width: size.width, height: C.groundH)
        )
        gNode.position = CGPoint(x: size.width / 2, y: C.groundH / 2)
        gNode.zPosition = 10; gNode.name = "ground"
        gNode.physicsBody = SKPhysicsBody(rectangleOf: gNode.size)
        gNode.physicsBody?.isDynamic      = false
        gNode.physicsBody?.categoryBitMask    = PhysicsCategory.ground
        gNode.physicsBody?.contactTestBitMask = PhysicsCategory.bird
        gNode.physicsBody?.collisionBitMask   = 0
        addChild(gNode)

        let grass = SKSpriteNode(
            color: SKColor(red: 0.47, green: 0.72, blue: 0.23, alpha: 1),
            size: CGSize(width: size.width, height: 14)
        )
        grass.position = CGPoint(x: 0, y: C.groundH / 2 - 7)
        gNode.addChild(grass)
    }

    private func setupBird() {
        bird = SKSpriteNode(texture: SKTexture(imageNamed: "bird"), size: C.birdSize)
        bird.position  = CGPoint(x: size.width * 0.25, y: size.height * 0.50)
        bird.zPosition = 5

        let radius = min(C.birdSize.width, C.birdSize.height) / 2 - 6
        bird.physicsBody = SKPhysicsBody(circleOfRadius: radius)
        bird.physicsBody?.isDynamic           = false   // enabled on first tap
        bird.physicsBody?.allowsRotation      = false
        bird.physicsBody?.categoryBitMask     = PhysicsCategory.bird
        bird.physicsBody?.contactTestBitMask  = PhysicsCategory.pipe | PhysicsCategory.ground
        bird.physicsBody?.collisionBitMask    = 0
        addChild(bird)
    }

    private func loadSounds() {
        flapPlayer = loadAudio("flap")
        hitPlayer  = loadAudio("hit")
    }

    private func loadAudio(_ name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else { return nil }
        let p = try? AVAudioPlayer(contentsOf: url)
        p?.prepareToPlay(); return p
    }

    // MARK: - Touch input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isGameOver else { return }
        if !physicsLive {
            physicsLive = true
            bird.physicsBody?.isDynamic = true
            startSpawningPipes()
        }
        flap()
    }

    private func flap() {
        bird.physicsBody?.velocity = CGVector.zero
        bird.physicsBody?.applyImpulse(CGVector(dx: 0, dy: C.jumpImpulse))
        flapPlayer?.currentTime = 0; flapPlayer?.play()
    }

    // MARK: - Pipe spawning

    private func startSpawningPipes() {
        let first = SKAction.wait(forDuration: 1.2)
        let spawn = SKAction.run { [weak self] in self?.spawnPipePair() }
        let wait  = SKAction.wait(forDuration: C.spawnInterval)
        run(SKAction.sequence([first, spawn,
            SKAction.repeatForever(SKAction.sequence([wait, spawn]))]), withKey: "pipes")
    }

    private func spawnPipePair() {
        guard !isGameOver else { return }

        let minH: CGFloat = 60
        let maxH = size.height - C.groundH - C.pipeGap - minH
        guard maxH > minH else { return }
        let topH        = CGFloat.random(in: minH...maxH)
        let botTopY     = size.height - topH - C.pipeGap
        let botH        = botTopY - C.groundH
        guard botH > 0 else { return }

        let speedBonus  = min(CGFloat(score) * C.speedPerPoint, C.maxSpeedBonus)
        let speed       = C.basePipeSpeed + speedBonus
        let travel      = size.width + C.pipeW * 2 + 20
        let duration    = TimeInterval(travel / speed)

        let container   = SKNode()
        container.position  = CGPoint(x: size.width + C.pipeW + 10, y: 0)
        container.zPosition = 3; container.name = "pipePair"
        addChild(container)

        // Top pipe body
        addSeg(container, y: size.height - (topH - C.capH) / 2,
               w: C.pipeW, h: topH - C.capH)
        // Top pipe cap
        addSeg(container, y: size.height - topH + C.capH / 2,
               w: C.pipeW + C.capExtra * 2, h: C.capH, cap: true)
        // Bottom pipe cap
        addSeg(container, y: C.groundH + botH - C.capH / 2,
               w: C.pipeW + C.capExtra * 2, h: C.capH, cap: true)
        // Bottom pipe body
        addSeg(container, y: C.groundH + (botH - C.capH) / 2,
               w: C.pipeW, h: botH - C.capH)

        // Invisible score sensor in the gap
        let sensorY = size.height - topH - C.pipeGap / 2
        let sensor  = SKSpriteNode(color: .clear,
                                   size: CGSize(width: 4, height: C.pipeGap - 10))
        sensor.position   = CGPoint(x: 0, y: sensorY)
        sensor.name       = "sensor"
        sensor.physicsBody = SKPhysicsBody(rectangleOf: sensor.size)
        sensor.physicsBody?.isDynamic           = false
        sensor.physicsBody?.affectedByGravity   = false
        sensor.physicsBody?.categoryBitMask     = PhysicsCategory.score
        sensor.physicsBody?.contactTestBitMask  = PhysicsCategory.bird
        sensor.physicsBody?.collisionBitMask    = 0
        container.addChild(sensor)

        let move   = SKAction.moveBy(x: -travel, y: 0, duration: duration)
        container.run(SKAction.sequence([move, SKAction.removeFromParent()]))
    }

    private func addSeg(_ parent: SKNode, y: CGFloat, w: CGFloat, h: CGFloat, cap: Bool = false) {
        let color = cap
            ? SKColor(red: 0.26, green: 0.62, blue: 0.28, alpha: 1)
            : SKColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1)
        let seg = SKSpriteNode(color: color, size: CGSize(width: w, height: h))
        seg.position = CGPoint(x: 0, y: y)
        seg.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: w, height: h))
        seg.physicsBody?.isDynamic           = false
        seg.physicsBody?.affectedByGravity   = false
        seg.physicsBody?.categoryBitMask     = PhysicsCategory.pipe
        seg.physicsBody?.contactTestBitMask  = PhysicsCategory.bird
        seg.physicsBody?.collisionBitMask    = 0
        parent.addChild(seg)
    }

    // MARK: - Per-frame update

    override func update(_ currentTime: TimeInterval) {
        guard physicsLive, !isGameOver else { return }
        // Rotate bird: nose-up when rising, nose-down when falling
        let vy = bird.physicsBody?.velocity.dy ?? 0
        bird.zRotation = max(-.pi / 2, min(.pi / 6, vy / 600))
        // Kill if above ceiling
        if bird.position.y > size.height { triggerGameOver() }
    }

    // MARK: - Collision

    func didBegin(_ contact: SKPhysicsContact) {
        let mask = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if mask & PhysicsCategory.score != 0 {
            // Disable sensor so it can't fire again
            let sensorBody = contact.bodyA.categoryBitMask == PhysicsCategory.score
                ? contact.bodyA : contact.bodyB
            sensorBody.categoryBitMask = 0
            score += 1
            onScore?()
            return
        }
        if mask & (PhysicsCategory.pipe | PhysicsCategory.ground) != 0 {
            triggerGameOver()
        }
    }

    // MARK: - Game over

    private func triggerGameOver() {
        guard !isGameOver else { return }
        isGameOver = true
        removeAction(forKey: "pipes")
        bird.physicsBody?.isDynamic = false
        bird.physicsBody?.velocity  = .zero

        hitPlayer?.currentTime = 0; hitPlayer?.play()

        // Screen shake
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -8, y: 0, duration: 0.05),
            SKAction.moveBy(x: 16, y: 0, duration: 0.05),
            SKAction.moveBy(x: -8, y: 0, duration: 0.05),
        ])
        camera?.run(shake)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            self?.onGameOver?(self?.score ?? 0)
        }
    }
}
