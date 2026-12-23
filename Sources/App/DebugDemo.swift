#if DEBUG
import Foundation

/// Shows one moment without a finger, for screenshots: launch with `-demo video`. It is not part of the release version.
enum DebugDemo: String {
    case menu
    case boost
    /// Lights the next island, as soon as a video is loaded.
    case island
    case video
    /// Goes on from an island, as soon as an ad is loaded.
    case ad

    static func fromLaunchArguments() -> DebugDemo? {
        UserDefaults.standard.string(forKey: "demo").flatMap { DebugDemo(rawValue: $0) }
    }
}
#endif
