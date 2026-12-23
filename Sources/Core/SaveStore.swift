import Foundation

/// Keeps the game on the device. There is no account and no server.
struct SaveStore {
    private let defaults: UserDefaults
    private let key = "prismworks.save"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load(config: GameConfig, now: Double) -> WorksState {
        guard let data = defaults.data(forKey: key),
              let state = try? JSONDecoder().decode(WorksState.self, from: data)
        else { return .new(config: config, now: now) }
        return state.repaired(config: config, now: now)
    }

    func save(_ state: WorksState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: key)
    }
}
