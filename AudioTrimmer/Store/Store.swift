import Foundation

@Observable @MainActor
final class Store<State, Action> {
    private(set) var state: State
    private let reducer: (inout State, Action) -> Effect<Action>
    private var tasks: [String: Task<Void, Never>] = [:]

    init(initialState: State, reducer: @escaping (inout State, Action) -> Effect<Action>) {
        self.state = initialState
        self.reducer = reducer
    }

    func send(_ action: Action) {
        let effect = reducer(&state, action)
        handle(effect)
    }

    private func handle(_ effect: Effect<Action>) {
        switch effect {
        case .none:
            break
        case .run(let id, let operation):
            tasks[id]?.cancel()
            tasks[id] = Task { [weak self] in
                await operation { [weak self] action in
                    guard let self else { return }
                    await MainActor.run { self.send(action) }
                }
            }
        case .cancel(let id):
            tasks[id]?.cancel()
            tasks[id] = nil
        }
    }
}
