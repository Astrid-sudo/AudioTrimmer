import Foundation

// MARK: - Effect
//
// A description of a side effect in the TCA pattern.
//
// What is a side effect?
// Any work a function does beyond computing its return value — launching an async
// Task, making a network request, waiting for time to pass, writing to disk, etc.
//
// The TCA approach:
// The Reducer (a pure function) only updates State synchronously.
// If async work is also needed, the Reducer does NOT execute it directly.
// Instead, it returns an Effect — a description of what should happen —
// and the Store executes it.
//
// Why this separation?
// The Reducer stays a pure function: same input → same output, easy to test.
// All async work is executed in one place (Store), easy to trace.

enum Effect<Action> {

    // No side effect. The Reducer updated State and we're done.
    // Most synchronous operations (updating offsets, toggling flags) return .none.
    case none

    // Launch a named async operation.
    //
    // id: A name for this async work, e.g. "playback".
    //     The Store uses the id to track the Task's lifetime.
    //     If a new .run arrives with the same id, the Store cancels
    //     the existing Task before starting the new one.
    //
    // operation: The async work to perform.
    //     It receives a `send` function as a parameter.
    //     After completing each stage of work, call send(someAction)
    //     to feed the result back into the Store and trigger the Reducer again.
    //
    // Example from this project — the playback tick loop:
    //     operation = { send in
    //         while !Task.isCancelled {
    //             try? await Task.sleep(for: .milliseconds(50))
    //             await send(.playbackTick)   // fires an Action every 50ms
    //         }
    //     }
    case run(id: String, operation: (@escaping (Action) async -> Void) async -> Void)

    // Cancel the async Task registered under this id.
    // Safe to call even when no Task is running under that id (no-op).
    //
    // Examples from this project:
    //   User taps Pause → return .cancel(id: "playback") → tick loop stops
    //   User starts dragging → return .cancel(id: "playback") → tick stops regardless of play state
    case cancel(id: String)
}
