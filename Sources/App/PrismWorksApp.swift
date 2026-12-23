import SwiftUI

@main
struct PrismWorksApp: App {
    var body: some Scene {
        WindowGroup {
            if Self.isTesting {
                Color.black
            } else {
                GameView()
                    .ignoresSafeArea()
                    .statusBarHidden()
            }
        }
    }

    /// The tests check the rules and the purchase. A game running behind them would only slow them down.
    private static var isTesting: Bool {
        #if DEBUG
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        #else
        false
        #endif
    }
}
