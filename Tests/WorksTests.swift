import XCTest
@testable import PrismWorks

/// The rules of the economy, the routes and the time away. Press Command-U in Xcode to run them.
final class WorksTests: XCTestCase {
    private let config = GameConfig.standard

    private func richState(lastActiveAt: Double = 1000) -> WorksState {
        WorksState(
            light: 10_000,
            totalEarned: 100_000,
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

    func testADamagedSaveIsRepaired() {
        var broken = richState()
        broken.light = -.infinity
        broken.totalEarned = .nan
        broken.levels = UpgradeLevels(speed: -3, value: 9999, capacity: 0)
        broken.unlockedRoutes = []
        broken.progress.flow = 7
        let fixed = broken.repaired(config: config, now: 77)
        XCTAssertEqual(fixed.light, 0)
        XCTAssertEqual(fixed.totalEarned, 0)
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
            300: (2412.486414227422, UpgradeLevels(speed: 16, value: 12, capacity: 3), .flow),
            900: (533_558.8284994885, UpgradeLevels(speed: 41, value: 35, capacity: 13), .growth),
            3600: (176_001_536.76716125, UpgradeLevels(speed: 68, value: 61, capacity: 23), .growth)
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
