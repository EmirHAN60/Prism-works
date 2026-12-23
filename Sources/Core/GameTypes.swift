/// The three places the prism can send the beam to, in unlock order.
enum Route: String, Codable, CaseIterable {
    case flow
    case growth
    case pulse
}

enum Upgrade: String, Codable, CaseIterable {
    case speed
    case value
    case capacity
}

struct UpgradeLevels: Codable, Equatable {
    var speed: Int
    var value: Int
    var capacity: Int

    subscript(upgrade: Upgrade) -> Int {
        get {
            switch upgrade {
            case .speed: speed
            case .value: value
            case .capacity: capacity
            }
        }
        set {
            switch upgrade {
            case .speed: speed = newValue
            case .value: value = newValue
            case .capacity: capacity = newValue
            }
        }
    }
}

/// How full each chamber is, from 0 to 1. For Pulse this is its energy.
struct ChamberProgress: Codable, Equatable {
    var flow = 0.0
    var growth = 0.0
    var pulse = 0.0

    subscript(route: Route) -> Double {
        get {
            switch route {
            case .flow: flow
            case .growth: growth
            case .pulse: pulse
            }
        }
        set {
            switch route {
            case .flow: flow = newValue
            case .growth: growth = newValue
            case .pulse: pulse = newValue
            }
        }
    }
}

/// One or more harvests of the same route within one step.
struct Harvest: Equatable {
    let route: Route
    let count: Double
    let amount: Double
}

struct StepResult: Equatable {
    let harvests: [Harvest]
    let unlocked: [Route]
}

/// What happened while the game was closed or in the background.
struct AwayReport: Equatable {
    let awaySeconds: Double
    let isCapped: Bool
    let earned: Double
    let bursts: Int
    let unlocked: [Route]
}
