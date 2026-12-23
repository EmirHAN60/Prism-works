/// Everything that is saved. All of it stays on the device.
struct WorksState: Codable, Equatable {
    var light: Double
    var totalEarned: Double
    /// Light earned under this sky. It lights the islands and is never spent.
    var skyEarned: Double
    var sky: Int
    var litIslands: Int
    /// The hint about surges stays until the player has used one.
    var knowsSurge: Bool
    /// Time left of the boost from a video. It runs only while playing. Nil in saves from before there were videos.
    var videoBoostSecondsLeft: Double?
    var levels: UpgradeLevels
    var unlockedRoutes: [Route]
    var activeRoute: Route
    var progress: ChamberProgress
    /// Seconds since 1970. Only moves forward.
    var lastActiveAt: Double

    static func new(config: GameConfig, now: Double) -> WorksState {
        WorksState(
            light: 0,
            totalEarned: 0,
            skyEarned: 0,
            sky: 1,
            litIslands: 0,
            knowsSurge: false,
            videoBoostSecondsLeft: 0,
            levels: UpgradeLevels(speed: config.startLevel, value: config.startLevel, capacity: config.startLevel),
            unlockedRoutes: [.flow],
            activeRoute: .flow,
            progress: ChamberProgress(),
            lastActiveAt: now
        )
    }

    /// The same state with anything out of range put right, so a damaged save cannot break the game.
    func repaired(config: GameConfig, now: Double) -> WorksState {
        func sound(_ value: Double, or fallback: Double) -> Double {
            value.isFinite && value >= 0 ? value : fallback
        }
        var clean = self
        clean.light = sound(light, or: 0)
        clean.totalEarned = max(clean.light, sound(totalEarned, or: 0))
        clean.skyEarned = min(clean.totalEarned, sound(skyEarned, or: clean.totalEarned))
        clean.videoBoostSecondsLeft = min(config.videoBoostSeconds, sound(videoBoostSecondsLeft ?? 0, or: 0))
        clean.sky = min(config.lastSky, max(1, sky))
        clean.litIslands = min(config.islandGoals.count, max(0, litIslands))
        for upgrade in Upgrade.allCases {
            clean.levels[upgrade] = min(config.maxLevel, max(config.startLevel, levels[upgrade]))
        }
        clean.unlockedRoutes = Route.allCases.filter { $0 == .flow || unlockedRoutes.contains($0) }
        if !clean.unlockedRoutes.contains(activeRoute) { clean.activeRoute = .flow }
        for route in Route.allCases {
            clean.progress[route] = min(0.999999, sound(progress[route], or: 0))
        }
        clean.lastActiveAt = sound(lastActiveAt, or: now)
        return clean
    }
}
