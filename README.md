# Flappy Bird — SwiftUI + SpriteKit

A native iOS Flappy Bird clone built entirely in Swift.

## Stack
- **SwiftUI** — Start screen, Game Over card, score overlay
- **SpriteKit** — Physics engine, game loop, collision detection, pipe spawning
- **AVFoundation** — Tap and death sound effects

## Features
- Gravity-based physics with tap-to-flap
- Scrolling animated cloud background
- Custom bird photo asset
- Best score saved via UserDefaults
- Difficulty increases gradually with score
- Screen shake on death

## Run on device
1. Open `FlappyBirdSwift.xcodeproj` in Xcode
2. Set your Apple ID under **Signing & Capabilities**
3. Select your iPhone as the target device
4. Press **▶ Run** (`Cmd + R`)

## Requirements
- iOS 16+
- Xcode 15+
