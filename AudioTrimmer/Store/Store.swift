import Foundation

// MARK: - Store
//
// The central orchestrator of the TCA architecture.
//
// The Store does three things:
//   1. Holds the single source of truth: State
//   2. On receiving an Action, calls the Reducer to update State synchronously
//   3. Executes the Effect the Reducer returns (async work)
//
// Full data flow:
//
//   View calls store.send(.someAction)
//       ↓
//   Reducer updates state synchronously, returns an Effect
//       ↓
//   Store executes the Effect (e.g. launches a Task)
//       ↓
//   Task runs in the background; when done, calls send(.anotherAction)
//       ↓
//   Back to the top — the loop continues
//
// Why @Observable?
// SwiftUI automatically tracks which @Observable properties a View reads.
// When State is mutated by the Reducer, every View that read from it re-renders.
//
// Why @MainActor?
// State mutations and UI rendering must happen on the main thread.
// @MainActor enforces this without manual thread management.

@Observable @MainActor
final class Store<State, Action> {

    // The app's current state — the single source of truth.
    // private(set): external callers can read but never write directly.
    // The only way to change state is through send().
    private(set) var state: State

    // The pure function that decides how State changes for each Action.
    // Signature: (inout State, Action) -> Effect<Action>
    //   inout: the Reducer mutates State in place, no copy needed.
    private let reducer: (inout State, Action) -> Effect<Action>

    // All currently running async Tasks, keyed by their id.
    // Used by .cancel(id:) to find and stop a specific Task.
    // Used by .run(id:) to cancel an existing Task before starting a new one.
    private var tasks: [String: Task<Void, Never>] = [:]

    init(initialState: State, reducer: @escaping (inout State, Action) -> Effect<Action>) {
        self.state = initialState
        self.reducer = reducer
    }

    // MARK: - Public Interface
    //
    // The only way for a View to trigger any state change.
    // There is no other method that modifies state — this enforces unidirectional data flow.
    func send(_ action: Action) {
        // Step 1: Call the Reducer. State is updated synchronously and immediately.
        let effect = reducer(&state, action)

        // Step 2: Execute whatever side effect the Reducer described.
        handle(effect)
    }

    // MARK: - Effect Executor
    //
    // The only place in the entire architecture where side effects actually run.
    // The Reducer only *describes* what should happen; the Store *executes* it here.
    private func handle(_ effect: Effect<Action>) {
        switch effect {
        case .none:
            break

        case .run(let id, let operation):
            // Cancel any existing Task under the same id before launching a new one.
            // This gives .run the combined behaviour of "replace if already running".
            // Example: tapping a KeyTime mid-playback automatically replaces the old tick Task.
            tasks[id]?.cancel()

            tasks[id] = Task { [weak self] in
                // Pass a `send` callback into the operation.
                // When the operation calls send(action), it hops back to the main actor
                // via MainActor.run before calling store.send() — keeping all state
                // mutations on the main thread.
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
