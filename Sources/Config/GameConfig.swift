import Foundation

/// Every number and formula of the economy. `CONFIG` and `Economy` in Web/index.html hold the same ones.
struct GameConfig {
    struct UpgradeCost {
        let baseCost: Double
        /// Each level costs this many times the one before.
        let costGrowth: Double
    }

    struct RouteRule {
        /// Light to earn in total before the route opens.
        let unlockAt: Double
        /// Harvests per tick of `ratePerSec`. A low cadence means a long wait for a big harvest.
        let cadence: Double
        /// What one crystal is worth compared with one from Flow.
        let crystalWorth: Double
        /// The upgrade that lifts this route in jumps.
        let boostedBy: Upgrade
        /// The route's crystals are worth `routeBoost` times more at every multiple of this level.
        let boostEvery: Int
    }

    static let standard = GameConfig()

    // MARK: Upgrades

    let startLevel = 1
    let maxLevel = 200
    private let speedCost = UpgradeCost(baseCost: 10, costGrowth: 1.24)
    private let valueCost = UpgradeCost(baseCost: 25, costGrowth: 1.25)
    private let capacityCost = UpgradeCost(baseCost: 80, costGrowth: 1.75)

    private let baseRatePerSec = 0.5
    private let rateStepPerLevel = 0.1
    private let baseValuePerUnit = 1.0
    private let valueGrowthPerLevel = 1.08
    private let baseCapacity = 3
    private let capacityPerLevel = 1

    // MARK: Routes

    let routeBoost = 1.5
    private let flow = RouteRule(unlockAt: 0, cadence: 1, crystalWorth: 1, boostedBy: .speed, boostEvery: 10)
    private let growth = RouteRule(unlockAt: 250, cadence: 0.2, crystalWorth: 5.75, boostedBy: .value, boostEvery: 10)
    private let pulse = RouteRule(unlockAt: 4000, cadence: 0.05, crystalWorth: 28, boostedBy: .capacity, boostEvery: 4)

    /// Unlocked routes without the beam keep working at this share of their speed.
    let unlitShare = 0.2

    // MARK: Surge

    /// A route that rested this long works `surgeBoost` times as fast for a while when the beam comes back.
    let restSeconds = 30.0
    let surgeSeconds = 12.0
    let surgeBoost = 2.0
    /// Leaving this soon does not use the rest up, so the beam can pass over a route on its way.
    let surgeGraceSeconds = 1.5

    // MARK: Islands and skies

    /// The purpose: light earned under this sky lights the dark islands, one goal after the other.
    let islandGoals: [Double] = [60, 400, 4000, 40_000, 500_000, 5_000_000, 40_000_000, 300_000_000]
    /// Every sky asks for this many times more than the one before.
    private let goalGrowthPerSky = 20.0
    /// Every lit island and every finished sky multiplies all income.
    let islandBoost = 1.15
    let skyBoost = 2.0
    let lastSky = 99

    // MARK: Videos and ads

    /// A video the player chooses to watch doubles the light for a while, or doubles what came in while away.
    let videoBoost = 2.0
    let videoBoostSeconds = 600.0
    /// Videos are offered from the first lit island on, ads after islands from the third.
    let firstVideoIsland = 1
    let firstAdIsland = 3
    let secondsBetweenAds = 240.0

    // MARK: Time away

    /// Time away counts at this share, for every route alike.
    let offlineEfficiency = 0.5
    let maxOfflineSeconds: Double = 8 * 3600
    /// Shorter breaks are paid without showing the summary.
    let awayReportAfterSeconds = 60.0

    // MARK: Saving

    let secondsBetweenSaves = 5.0

    // MARK: Formulas

    func rule(_ route: Route) -> RouteRule {
        switch route {
        case .flow: flow
        case .growth: growth
        case .pulse: pulse
        }
    }

    func route(boostedBy upgrade: Upgrade) -> Route {
        switch upgrade {
        case .speed: .flow
        case .value: .growth
        case .capacity: .pulse
        }
    }

    /// Price of going from `level` to the next one.
    func cost(_ upgrade: Upgrade, level: Int) -> Double {
        let price: UpgradeCost
        switch upgrade {
        case .speed: price = speedCost
        case .value: price = valueCost
        case .capacity: price = capacityCost
        }
        return (price.baseCost * pow(price.costGrowth, Double(level - 1))).rounded(.up)
    }

    func ratePerSec(level: Int) -> Double {
        baseRatePerSec * (1 + rateStepPerLevel * Double(level - 1))
    }

    func valuePerUnit(level: Int) -> Double {
        baseValuePerUnit * pow(valueGrowthPerLevel, Double(level - 1))
    }

    /// Crystals in one harvest.
    func capacity(level: Int) -> Int {
        baseCapacity + capacityPerLevel * (level - 1)
    }

    func boost(_ route: Route, levels: UpgradeLevels) -> Double {
        let routeRule = rule(route)
        return pow(routeBoost, Double(levels[routeRule.boostedBy] / routeRule.boostEvery))
    }

    func nextBoostLevel(_ route: Route, level: Int) -> Int {
        let every = rule(route).boostEvery
        return (level / every + 1) * every
    }

    /// Harvests per second while the beam is on the route.
    func harvestsPerSec(_ route: Route, levels: UpgradeLevels) -> Double {
        ratePerSec(level: levels.speed) * rule(route).cadence
    }

    func islandGoal(_ index: Int, sky: Int) -> Double {
        islandGoals[index] * pow(goalGrowthPerSky, Double(sky - 1))
    }

    func worldBoost(litIslands: Int, sky: Int) -> Double {
        pow(islandBoost, Double(litIslands)) * pow(skyBoost, Double(sky - 1))
    }

    /// Worth of one harvest before the boost from islands and skies.
    func harvestValue(_ route: Route, levels: UpgradeLevels) -> Double {
        let crystals = Double(capacity(level: levels.capacity))
        let crystalValue = valuePerUnit(level: levels.value) * rule(route).crystalWorth
        return crystals * crystalValue * boost(route, levels: levels)
    }
}
