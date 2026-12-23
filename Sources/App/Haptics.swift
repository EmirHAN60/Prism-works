import UIKit

/// Short vibrations. iPhones without haptics, and players who turned them off, simply feel nothing.
@MainActor
final class Haptics {
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let notice = UINotificationFeedbackGenerator()

    /// Wakes the hardware so that the next vibration has no delay.
    func prepare() {
        light.prepare()
        medium.prepare()
        notice.prepare()
    }

    func buy() {
        light.impactOccurred(intensity: 0.6)
        light.prepare()
    }

    func switchRoute(isSurge: Bool) {
        medium.impactOccurred(intensity: isSurge ? 1 : 0.6)
        medium.prepare()
    }

    func success() {
        notice.notificationOccurred(.success)
        notice.prepare()
    }
}
