/// The rules of the game, with no drawing code.
struct WorksSimulation {
    let config: GameConfig
    private(set) var state: WorksState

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

    /// Harvests per second right now.
    func currentHarvestsPerSec(_ route: Route) -> Double {
        config.harvestsPerSec(route, levels: state.levels) * share(route)
    }

    var incomePerSec: Double {
        Route.allCases.reduce(0) { sum, route in
            sum + currentHarvestsPerSec(route) * config.harvestValue(route, levels: state.levels)
        }
    }

    /// Moves the beam to the next unlocked route. Returns false when there is no other one yet.
    mutating func switchRoute() -> Bool {
        let open = Route.allCases.filter { isUnlocked($0) }
        guard open.count > 1, let index = open.firstIndex(of: state.activeRoute) else { return false }
        state.activeRoute = open[(index + 1) % open.count]
        return true
    }

    // MARK: Time

    /// Fills every unlocked chamber and harvests the full ones.
    /// Pulse follows the same rule: a full chamber discharges by itself, in play and while away.
    mutating func advance(seconds: Double) -> StepResult {
        var harvests: [Harvest] = []
        for route in state.unlockedRoutes {
            let filled = state.progress[route] + seconds * currentHarvestsPerSec(route)
            let count = filled.rounded(.down)
            state.progress[route] = filled - count
            guard count > 0 else { continue }
            let amount = count * config.harvestValue(route, levels: state.levels)
            state.light += amount
            state.totalEarned += amount
            harvests.append(Harvest(route: route, count: count, amount: amount))
        }
        return StepResult(harvests: harvests, unlocked: unlockReachedRoutes())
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
        let result = advance(seconds: counted * config.offlineEfficiency)
        let bursts = result.harvests.first { $0.route == .pulse }?.count ?? 0
        return AwayReport(
            awaySeconds: away,
            isCapped: away > config.maxOfflineSeconds,
            earned: result.harvests.reduce(0) { $0 + $1.amount },
            bursts: Int(bursts),
            unlocked: result.unlocked
        )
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
