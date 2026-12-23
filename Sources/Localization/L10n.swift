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
