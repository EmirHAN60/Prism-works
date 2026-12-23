import Foundation

/// Every text the player can see. Translations live in `Resources/Localizable.xcstrings`.
/// iOS picks the device's language and falls back to English.
enum L10n {
    static func name(_ route: Route) -> String {
        switch route {
        case .flow: String(localized: "flow", defaultValue: "Flow")
        case .growth: String(localized: "growth", defaultValue: "Growth")
        case .pulse: String(localized: "pulse", defaultValue: "Pulse")
        }
    }

    static func trait(_ route: Route) -> String {
        switch route {
        case .flow: String(localized: "flowTrait", defaultValue: "Steady")
        case .growth: String(localized: "growthTrait", defaultValue: "Slow but valuable")
        case .pulse: String(localized: "pulseTrait", defaultValue: "Charges, then bursts")
        }
    }

    static func name(_ upgrade: Upgrade) -> String {
        switch upgrade {
        case .speed: String(localized: "speed", defaultValue: "Output Speed")
        case .value: String(localized: "value", defaultValue: "Crystal Value")
        case .capacity: String(localized: "capacity", defaultValue: "Chamber Capacity")
        }
    }

    // The first card and the hints.
    static var introTitle: String { String(localized: "introTitle", defaultValue: "The islands have gone dark") }
    static var introLight: String { String(localized: "introLight", defaultValue: "Your crystals make light") }
    static var introUpgrade: String { String(localized: "introUpgrade", defaultValue: "Buy upgrades to make more") }
    static var introPrism: String { String(localized: "introPrism", defaultValue: "Tap the prism to move the beam") }
    static var start: String { String(localized: "start", defaultValue: "Start") }
    static var buyHint: String { String(localized: "buyHint", defaultValue: "Buy this to earn faster") }

    static func introIslands(_ count: Int) -> String {
        String(localized: "introIslands", defaultValue: "Goal: light all \(String(count)) islands")
    }

    static func tapForBoost(_ multiplier: String) -> String {
        String(localized: "tapForBoost", defaultValue: "Tap for \(multiplier)")
    }

    // Islands and skies.
    static var lightIsland: String { String(localized: "lightIsland", defaultValue: "Tap to light the island!") }
    static var flyReady: String { String(localized: "flyReady", defaultValue: "Fly to the next sky!") }
    static var travelTitle: String { String(localized: "travelTitle", defaultValue: "All islands shine again!") }
    static var travelBoost: String { String(localized: "travelBoost", defaultValue: "More light for good") }
    static var travelReset: String { String(localized: "travelReset", defaultValue: "New dark islands. Upgrades start over.") }
    static var travel: String { String(localized: "travel", defaultValue: "Fly on") }

    static func goal(island: Int, of count: Int) -> String {
        String(localized: "goal", defaultValue: "Light island \(String(island)) of \(String(count))")
    }

    static func islandLit(gain: String) -> String {
        String(localized: "islandLit", defaultValue: "Island lit! \(gain) light")
    }

    static func welcome(sky: Int) -> String {
        String(localized: "welcomeSky", defaultValue: "Sky \(String(sky))")
    }

    // Videos, ads and the purchase.
    static var next: String { String(localized: "next", defaultValue: "Continue") }
    static var removeAds: String { String(localized: "removeAds", defaultValue: "Remove ads") }
    static var removeAdsNote: String {
        String(localized: "removeAdsNote", defaultValue: "Removes the ads after islands. Videos you choose to watch stay.")
    }
    static var restore: String { String(localized: "restore", defaultValue: "Restore purchases") }
    static var privacy: String { String(localized: "privacy", defaultValue: "Privacy choices") }
    static var cancel: String { String(localized: "cancel", defaultValue: "Cancel") }
    static var ok: String { String(localized: "ok", defaultValue: "OK") }
    static var adsRemoved: String { String(localized: "adsRemoved", defaultValue: "Ads are removed. Thank you!") }
    static var nothingToRestore: String { String(localized: "nothingToRestore", defaultValue: "No earlier purchase was found.") }
    static var purchasePending: String { String(localized: "purchasePending", defaultValue: "The purchase is waiting for approval.") }
    static var purchaseFailed: String { String(localized: "purchaseFailed", defaultValue: "That didn’t work. Please try again later.") }

    static func removeAds(price: String) -> String {
        String(localized: "removeAdsPrice", defaultValue: "Remove ads (\(price))")
    }

    static func videoBoost(_ multiplier: String, duration: String) -> String {
        String(localized: "videoBoost", defaultValue: "\(multiplier) light for \(duration)")
    }

    static func videoCollect(_ multiplier: String) -> String {
        String(localized: "videoCollect", defaultValue: "Collect \(multiplier)")
    }

    static func boostStarted(_ multiplier: String) -> String {
        String(localized: "boostStarted", defaultValue: "\(multiplier) light is on!")
    }

    static var tapPrism: String { String(localized: "tapPrism", defaultValue: "Tap the prism") }
    static var awayTitle: String { String(localized: "awayTitle", defaultValue: "While you were away") }
    static var collect: String { String(localized: "collect", defaultValue: "Collect") }
    static var max: String { String(localized: "max", defaultValue: "Max") }

    static func level(_ level: Int) -> String {
        String(localized: "level", defaultValue: "Lv \(String(level))")
    }

    static func perSecond(_ amount: String) -> String {
        String(localized: "perSecond", defaultValue: "\(amount)/s")
    }

    static func nextBoost(route: String, multiplier: String, level: Int) -> String {
        String(localized: "nextBoost", defaultValue: "\(route) \(multiplier) at Lv \(String(level))")
    }

    static func unlocks(_ route: Route, at amount: String) -> String {
        String(localized: "unlocksAt", defaultValue: "\(name(route)) unlocks at \(amount) earned")
    }

    static func unlocked(_ route: Route) -> String {
        String(localized: "unlocked", defaultValue: "\(name(route)) unlocked")
    }

    static func bursts(_ count: Int) -> String {
        String(localized: "bursts", defaultValue: "Pulse discharges: \(String(count))")
    }

    static func capped(_ duration: String) -> String {
        String(localized: "capped", defaultValue: "Counted up to \(duration)")
    }

    static func duration(seconds: Double) -> String {
        let minutes = Int(seconds / 60)
        let hours = minutes / 60
        let rest = minutes % 60
        if hours == 0 {
            return String(localized: "minutes", defaultValue: "\(String(Swift.max(1, minutes))) min")
        }
        if rest == 0 {
            return String(localized: "hours", defaultValue: "\(String(hours)) h")
        }
        return String(localized: "hoursMinutes", defaultValue: "\(String(hours)) h \(String(rest)) min")
    }
}
