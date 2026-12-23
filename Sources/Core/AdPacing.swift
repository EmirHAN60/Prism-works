import Foundation

/// Keeps ads apart, so islands lit one after another do not each bring an ad. Times are in seconds.
struct AdPacing {
    private let secondsBetweenAds: Double
    private var lastAd = -Double.infinity

    init(config: GameConfig) {
        secondsBetweenAds = config.secondsBetweenAds
    }

    mutating func adShown(at now: Double) {
        lastAd = now
    }

    func isAdDue(at now: Double) -> Bool {
        now - lastAd >= secondsBetweenAds
    }
}
