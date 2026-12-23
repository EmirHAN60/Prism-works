import Foundation

/// Short numbers such as 12.4K, with the device's decimal sign.
enum NumberText {
    private static let suffixes = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]

    static func short(_ value: Double) -> String {
        var scaled = value
        var index = 0
        while scaled >= 999.5, index < suffixes.count - 1 {
            scaled /= 1000
            index += 1
        }
        let digits: Int
        if scaled >= 100 || scaled == scaled.rounded() {
            digits = 0
        } else if scaled >= 10 || index == 0 {
            digits = 1
        } else {
            digits = 2
        }
        // Rounds down, so the game never shows more light than there is.
        let factor = pow(10, Double(digits))
        let shown = (scaled * factor + 1e-9).rounded(.down) / factor
        return decimal(shown, digits: digits) + suffixes[index]
    }

    static func multiplier(_ value: Double) -> String {
        "×" + decimal(value, digits: 1)
    }

    static func wholeMultiplier(_ value: Double) -> String {
        "×" + decimal(value, digits: 0)
    }

    /// The gain of a multiplier: 1.15 is +15%.
    static func gain(_ multiplier: Double) -> String {
        "+" + (multiplier - 1).formatted(.percent.precision(.fractionLength(0)))
    }

    private static func decimal(_ value: Double, digits: Int) -> String {
        value.formatted(.number.precision(.fractionLength(digits)))
    }
}
