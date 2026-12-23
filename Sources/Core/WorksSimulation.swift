/// The rules of the game, with no drawing code.
struct WorksSimulation {
    let config: GameConfig
    private(set) var state: WorksState
    /// Rests and surges belong to playing, so they are not saved.
    private var rest = ChamberProgress()
    private(set) var surgeSecondsLeft = 0.0

    init(config: GameConfig, state: WorksState) {
        self.config = config
        self.state = state
    }

    // MARK: Routes

    func isUnlocked(_ route: Route) -> Bool {
        state.unlockedRoutes.contains(route)
    }

    var nextLockedRoute: Route? {
        Route.allCases.first { !isUnlocked($0) }
    }

    /// The part of its full speed a route works at right now.
    func share(_ route: Route) -> Double {
        guard isUnlocked(route) else { return 0 }
        return route == state.activeRoute ? 1 : config.unlitShare
    }

    var isSurging: Bool { surgeSecondsLeft > 0 }

    /// A route whose rest is over. The beam starts a surge there.
    func isRested(_ route: Route) -> Bool {
        isUnlocked(route) && route != state.activeRoute && rest[route] >= config.restSeconds
    }

    /// Harvests per second right now.
    func currentHarvestsPerSec(_ route: Route) -> Double {
        let surge = route == state.activeRoute && isSurging ? config.surgeBoost : 1
        return config.harvestsPerSec(route, levels: state.levels) * share(route) * surge * videoFactor
    }

    /// Light from one harvest, with the boost from islands and skies.
    func payout(_ route: Route) -> Double {
        config.harvestValue(route, levels: state.levels) * config.worldBoost(litIslands: state.litIslands, sky: state.sky)
    }

    /// What a route earns per second with the beam on it, without a surge.
    func litIncome(_ route: Route) -> Double {
        config.harvestsPerSec(route, levels: state.levels) * payout(route) * videoFactor
    }

    var incomePerSec: Double {
        Route.allCases.reduce(0) { $0 + currentHarvestsPerSec($1) * payout($1) }
    }

    var bestRoute: Route {
        state.unlockedRoutes.max { litIncome($0) < litIncome($1) } ?? .flow
    }

    /// Moves the beam to the next unlocked route. Returns false when there is no other one yet.
    mutating func switchRoute() -> Bool {
        let open = Route.allCases.filter { isUnlocked($0) }
        guard open.count > 1, let index = open.firstIndex(of: state.activeRoute) else { return false }
        let before = state.activeRoute
        let next = open[(index + 1) % open.count]
        let passedOver = surgeSecondsLeft > config.surgeSeconds - config.surgeGraceSeconds
        surgeSecondsLeft = isRested(next) ? config.surgeSeconds : 0
        if isSurging { state.knowsSurge = true }
        rest[before] = passedOver ? config.restSeconds : 0
        state.activeRoute = next
        return true
    }

    // MARK: Time

    /// Fills every unlocked chamber and harvests the full ones.
    /// Pulse follows the same rule: a full chamber discharges by itself, in play and while away.
    mutating func advance(seconds: Double) -> StepResult {
        var harvests: [Harvest] = []
        let surged = min(seconds, surgeSecondsLeft)
        surgeSecondsLeft -= surged
        let boosted = min(seconds, videoBoostSecondsLeft)
        state.videoBoostSecondsLeft = videoBoostSecondsLeft - boosted
        let videoExtra = config.videoBoost - 1
        for route in state.unlockedRoutes {
            let isActive = route == state.activeRoute
            rest[route] = isActive ? 0 : min(config.restSeconds, rest[route] + seconds)
            // A surge and a video boost multiply each other for as long as both last.
            let surgeExtra = isActive ? config.surgeBoost - 1 : 0
            var time = seconds + boosted * videoExtra + surged * surgeExtra
            time += min(boosted, surged) * videoExtra * surgeExtra
            let speed = config.harvestsPerSec(route, levels: state.levels) * share(route)
            let filled = state.progress[route] + time * speed
            let count = filled.rounded(.down)
            state.progress[route] = filled - count
            guard count > 0 else { continue }
            let amount = count * payout(route)
            earn(amount)
            harvests.append(Harvest(route: route, count: count, amount: amount))
        }
        return StepResult(harvests: harvests, unlocked: unlockReachedRoutes())
    }

    private mutating func earn(_ amount: Double) {
        state.light += amount
        state.totalEarned += amount
        state.skyEarned += amount
    }

    private mutating func unlockReachedRoutes() -> [Route] {
        let reached = Route.allCases.filter {
            !isUnlocked($0) && state.totalEarned >= config.rule($0).unlockAt
        }
        state.unlockedRoutes.append(contentsOf: reached)
        return reached
    }

    /// `lastActiveAt` only moves forward, so turning the clock back earns nothing.
    mutating func markActive(now: Double) {
        state.lastActiveAt = max(state.lastActiveAt, now)
    }

    mutating func returnFromAway(now: Double) -> AwayReport {
        let away = max(0, now - state.lastActiveAt)
        let counted = min(away, config.maxOfflineSeconds)
        markActive(now: now)
        surgeSecondsLeft = 0
        // A video boost waits for the player to come back.
        let boost = state.videoBoostSecondsLeft
        state.videoBoostSecondsLeft = 0
        let result = advance(seconds: counted * config.offlineEfficiency)
        state.videoBoostSecondsLeft = boost
        let bursts = result.harvests.first { $0.route == .pulse }?.count ?? 0
        return AwayReport(
            awaySeconds: away,
            isCapped: away > config.maxOfflineSeconds,
            earned: result.harvests.reduce(0) { $0 + $1.amount },
            bursts: Int(bursts),
            unlocked: result.unlocked
        )
    }

    // MARK: Islands and skies

    var hasDarkIsland: Bool { state.litIslands < config.islandGoals.count }

    /// Light to earn under this sky for the next island, or nil when all are lit.
    var goal: Double? {
        hasDarkIsland ? config.islandGoal(state.litIslands, sky: state.sky) : nil
    }

    var canLightIsland: Bool {
        guard let goal else { return false }
        return state.skyEarned >= goal
    }

    mutating func lightIsland() -> Bool {
        guard canLightIsland else { return false }
        state.litIslands += 1
        return true
    }

    /// Once every island shines, the journey goes on under a new dark sky.
    /// Light and upgrades start over. The boost from the finished sky stays.
    mutating func travel() -> Bool {
        guard !hasDarkIsland else { return false }
        let fresh = WorksState.new(config: config, now: state.lastActiveAt)
        state.light = 0
        state.skyEarned = 0
        state.litIslands = 0
        state.sky += 1
        state.levels = fresh.levels
        state.progress = fresh.progress
        surgeSecondsLeft = 0
        return true
    }

    // MARK: Videos

    var videoBoostSecondsLeft: Double { state.videoBoostSecondsLeft ?? 0 }
    var isVideoBoosted: Bool { videoBoostSecondsLeft > 0 }
    private var videoFactor: Double { isVideoBoosted ? config.videoBoost : 1 }

    /// Whether the player has ever lit this many islands under one sky.
    func hasLit(_ count: Int) -> Bool {
        state.sky > 1 || state.litIslands >= count
    }

    mutating func startVideoBoost() {
        state.videoBoostSecondsLeft = config.videoBoostSeconds
    }

    /// The reward for a video on the summary after a break. Returns the routes it opened.
    mutating func addLight(_ amount: Double) -> [Route] {
        earn(amount)
        return unlockReachedRoutes()
    }

    // MARK: Upgrades

    func isMaxed(_ upgrade: Upgrade) -> Bool {
        state.levels[upgrade] >= config.maxLevel
    }

    func canBuy(_ upgrade: Upgrade) -> Bool {
        !isMaxed(upgrade) && state.light >= config.cost(upgrade, level: state.levels[upgrade])
    }

    mutating func buy(_ upgrade: Upgrade) -> Bool {
        guard canBuy(upgrade) else { return false }
        state.light -= config.cost(upgrade, level: state.levels[upgrade])
        state.levels[upgrade] += 1
        return true
    }
}
