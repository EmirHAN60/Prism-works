import XCTest
@testable import PrismWorks

/// The rules of the economy, the routes and the time away. Press Command-U in Xcode to run them.
final class WorksTests: XCTestCase {
    private let config = GameConfig.standard

    private func richState(lastActiveAt: Double = 1000) -> WorksState {
        WorksState(
            light: 10_000,
            totalEarned: 100_000,
            skyEarned: 100_000,
            sky: 1,
            litIslands: 0,
            knowsSurge: false,
            videoBoostSecondsLeft: 0,
            levels: UpgradeLevels(speed: 12, value: 11, capacity: 6),
            unlockedRoutes: Route.allCases,
            activeRoute: .pulse,
            progress: ChamberProgress(flow: 0.1, growth: 0.2, pulse: 0.3),
            lastActiveAt: lastActiveAt
        )
    }

    private func simulation(_ state: WorksState) -> WorksSimulation {
        WorksSimulation(config: config, state: state)
    }

    private func assertClose(_ first: Double, _ second: Double, line: UInt = #line) {
        XCTAssertEqual(first, second, accuracy: 1e-6 * max(1, abs(second)), line: line)
    }

    func testManySmallStepsEqualOneLargeStep() {
        var small = simulation(richState())
        var large = simulation(richState())
        var bursts = 0.0
        for _ in 0..<36_000 {
            for harvest in small.advance(seconds: 0.1).harvests where harvest.route == .pulse { bursts += harvest.count }
        }
        let result = large.advance(seconds: 3600)
        assertClose(small.state.light, large.state.light)
        XCTAssertEqual(bursts, result.harvests.first { $0.route == .pulse }?.count)
    }

    func testTimeAwayFollowsTheSameRules() {
        var away = simulation(richState())
        let report = away.returnFromAway(now: 1000 + 7200)
        XCTAssertEqual(report.bursts, 189)
        XCTAssertFalse(report.isCapped)
        assertClose(report.earned, 179_179.98014865507)

        var playing = simulation(richState())
        _ = playing.advance(seconds: 7200 * config.offlineEfficiency)
        assertClose(away.state.light, playing.state.light)
        XCTAssertEqual(away.returnFromAway(now: 8200).earned, 0)
    }

    func testTimeAwayIsCapped() {
        var long = simulation(richState())
        var limit = simulation(richState())
        XCTAssertTrue(long.returnFromAway(now: 9_000_000).isCapped)
        _ = limit.returnFromAway(now: 1000 + config.maxOfflineSeconds)
        assertClose(long.state.light, limit.state.light)
    }

    func testTurningTheClockBackEarnsNothing() {
        var works = simulation(richState(lastActiveAt: 50_000))
        XCTAssertEqual(works.returnFromAway(now: 100).earned, 0)
        works.markActive(now: 200)
        XCTAssertEqual(works.state.lastActiveAt, 50_000)
        XCTAssertEqual(works.returnFromAway(now: 50_000).earned, 0)
        XCTAssertGreaterThan(works.returnFromAway(now: 50_100).earned, 0)
    }

    func testTheBeamVisitsUnlockedRoutesOnly() {
        var works = simulation(.new(config: config, now: 0))
        XCTAssertFalse(works.switchRoute())
        XCTAssertEqual(works.advance(seconds: 170).unlocked, [.growth])
        XCTAssertTrue(works.switchRoute())
        XCTAssertEqual(works.state.activeRoute, .growth)
        XCTAssertTrue(works.switchRoute())
        XCTAssertEqual(works.state.activeRoute, .flow)
    }

    func testARestedRouteSurgesWhenTheBeamComesBack() {
        var works = simulation(richState())
        _ = works.advance(seconds: config.restSeconds)
        XCTAssertTrue(works.isRested(.flow))
        XCTAssertFalse(works.isRested(.pulse))

        // From Pulse over Flow to Growth: passing over Flow does not use its rest up.
        XCTAssertTrue(works.switchRoute())
        XCTAssertTrue(works.isSurging)
        XCTAssertTrue(works.switchRoute())
        XCTAssertEqual(works.state.activeRoute, .growth)
        XCTAssertTrue(works.isSurging)
        XCTAssertTrue(works.isRested(.flow))

        // The surge adds as much as its length in extra time, however the time is cut.
        let before = works.state.progress.growth
        let speed = config.harvestsPerSec(.growth, levels: works.state.levels)
        let harvests = works.advance(seconds: 20).harvests.first { $0.route == .growth }?.count ?? 0
        assertClose(harvests + works.state.progress.growth - before, speed * (20 + config.surgeSeconds))
        XCTAssertFalse(works.isSurging)
    }

    func testIslandsAndTravel() {
        var state = richState()
        state.skyEarned = config.islandGoal(0, sky: 1)
        var works = simulation(state)
        let income = works.incomePerSec
        XCTAssertFalse(works.travel())
        XCTAssertTrue(works.lightIsland())
        XCTAssertFalse(works.lightIsland())
        assertClose(works.incomePerSec, income * config.islandBoost)

        state.litIslands = config.islandGoals.count
        works = simulation(state)
        XCTAssertNil(works.goal)
        XCTAssertTrue(works.travel())
        XCTAssertEqual(works.state.sky, 2)
        XCTAssertEqual(works.state.light, 0)
        XCTAssertEqual(works.state.levels, UpgradeLevels(speed: 1, value: 1, capacity: 1))
        XCTAssertEqual(works.state.unlockedRoutes, Route.allCases)
        XCTAssertEqual(works.goal, config.islandGoal(0, sky: 2))
        assertClose(works.payout(.flow), config.harvestValue(.flow, levels: works.state.levels) * config.skyBoost)
    }

    func testAVideoDoublesTheLight() {
        var works = simulation(richState())
        _ = works.advance(seconds: config.restSeconds)
        let income = works.incomePerSec
        works.startVideoBoost()
        assertClose(works.incomePerSec, income * config.videoBoost)

        // It multiplies with a surge, and it does not matter how the time is cut.
        XCTAssertTrue(works.switchRoute())
        XCTAssertTrue(works.isSurging)
        var small = works
        _ = works.advance(seconds: 700)
        for _ in 0..<7000 { _ = small.advance(seconds: 0.1) }
        assertClose(works.state.totalEarned, 155_389.3797300307)
        XCTAssertEqual(small.state.totalEarned, works.state.totalEarned, accuracy: works.state.totalEarned * 0.001)
        XCTAssertFalse(works.isVideoBoosted)

        // Time away neither uses it up nor is doubled by it.
        var state = richState()
        state.videoBoostSecondsLeft = 300
        var away = simulation(state)
        var plain = simulation(richState())
        assertClose(away.returnFromAway(now: 8200).earned, plain.returnFromAway(now: 8200).earned)
        XCTAssertEqual(away.videoBoostSecondsLeft, 300)

        var fresh = simulation(.new(config: config, now: 0))
        XCTAssertEqual(fresh.addLight(300), [.growth])
        XCTAssertEqual(fresh.state.skyEarned, 300)
    }

    func testAdsKeepTheirDistance() {
        var pacing = AdPacing(config: config)
        XCTAssertTrue(pacing.isAdDue(at: 10))
        pacing.adShown(at: 10)
        XCTAssertFalse(pacing.isAdDue(at: 9 + config.secondsBetweenAds))
        XCTAssertTrue(pacing.isAdDue(at: 10 + config.secondsBetweenAds))
        var state = richState()
        state.litIslands = config.firstAdIsland - 1
        XCTAssertFalse(simulation(state).hasLit(config.firstAdIsland))
        state.sky = 2
        XCTAssertTrue(simulation(state).hasLit(config.firstAdIsland))
    }

    func testASaveFromBeforeTheVideosStillLoads() throws {
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(richState())) as? [String: Any])
        XCTAssertNotNil(object.removeValue(forKey: "videoBoostSecondsLeft"))
        let old = try JSONDecoder().decode(WorksState.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(old.repaired(config: config, now: 5000), richState())
    }

    func testADamagedSaveIsRepaired() {
        var broken = richState()
        broken.videoBoostSecondsLeft = 1e9
        broken.light = -.infinity
        broken.totalEarned = .nan
        broken.skyEarned = 500
        broken.sky = -4
        broken.litIslands = 99
        broken.levels = UpgradeLevels(speed: -3, value: 9999, capacity: 0)
        broken.unlockedRoutes = []
        broken.progress.flow = 7
        let fixed = broken.repaired(config: config, now: 77)
        XCTAssertEqual(fixed.light, 0)
        XCTAssertEqual(fixed.totalEarned, 0)
        XCTAssertEqual(fixed.skyEarned, 0)
        XCTAssertEqual(fixed.sky, 1)
        XCTAssertEqual(fixed.videoBoostSecondsLeft, config.videoBoostSeconds)
        XCTAssertEqual(fixed.litIslands, config.islandGoals.count)
        XCTAssertEqual(fixed.levels, UpgradeLevels(speed: 1, value: config.maxLevel, capacity: 1))
        XCTAssertEqual(fixed.unlockedRoutes, [.flow])
        XCTAssertEqual(fixed.activeRoute, .flow)
        XCTAssertLessThan(fixed.progress.flow, 1)
    }

    func testSavingKeepsEverything() throws {
        let suite = "PrismWorksTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = SaveStore(defaults: defaults)
        store.save(richState())
        XCTAssertEqual(store.load(config: config, now: 5000), richState())
    }

    /// The same hour of play as in the browser version: the cheapest upgrade every 2 seconds, a new route every 90.
    func testAnHourMatchesTheBrowserVersion() {
        let expected: [Int: (total: Double, levels: UpgradeLevels, route: Route)] = [
            60: (114.24, UpgradeLevels(speed: 6, value: 2, capacity: 1), .flow),
            300: (3035.639622186211, UpgradeLevels(speed: 17, value: 12, capacity: 4), .flow),
            900: (905_425.5173157218, UpgradeLevels(speed: 43, value: 38, capacity: 14), .growth),
            3600: (238_331_271.73569033, UpgradeLevels(speed: 69, value: 63, capacity: 24), .growth)
        ]
        var works = simulation(.new(config: config, now: 0))
        for second in 1..<3601 {
            _ = works.advance(seconds: 1)
            if second % 2 == 0 {
                let levels = works.state.levels
                var cheapest = Upgrade.speed
                for upgrade in Upgrade.allCases
                where config.cost(upgrade, level: levels[upgrade]) < config.cost(cheapest, level: levels[cheapest]) {
                    cheapest = upgrade
                }
                _ = works.buy(cheapest)
            }
            if second % 90 == 0 { _ = works.switchRoute() }
            if let goal = expected[second] {
                assertClose(works.state.totalEarned, goal.total)
                XCTAssertEqual(works.state.levels, goal.levels)
                XCTAssertEqual(works.state.activeRoute, goal.route)
            }
        }
    }
}
