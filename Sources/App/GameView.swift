import SpriteKit
import SwiftUI

struct GameView: UIViewRepresentable {
    func makeUIView(context: Context) -> GameSKView { GameSKView(frame: .zero) }
    func updateUIView(_ uiView: GameSKView, context: Context) {}
}

/// Hosts the scene and keeps its size and safe area in step with the window.
final class GameSKView: SKView {
    private var gameScene: GameScene?

    override init(frame: CGRect) {
        super.init(frame: frame)
        ignoresSiblingOrder = true
        preferredFramesPerSecond = 60
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The game view is created in code")
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        arrangeScene()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        arrangeScene()
    }

    private func arrangeScene() {
        guard bounds.width > 0, bounds.height > 0 else { return }
        let insets = window?.safeAreaInsets ?? safeAreaInsets
        if let gameScene {
            gameScene.arrange(size: bounds.size, topInset: insets.top, bottomInset: insets.bottom)
        } else {
            let scene = GameScene(config: .standard, store: SaveStore(), size: bounds.size)
            scene.arrange(size: bounds.size, topInset: insets.top, bottomInset: insets.bottom)
            gameScene = scene
            presentScene(scene)
        }
    }
}
