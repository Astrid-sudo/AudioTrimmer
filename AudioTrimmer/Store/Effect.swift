import Foundation

enum Effect<Action> {
    case none
    case run(id: String, operation: (@escaping (Action) async -> Void) async -> Void)
    case cancel(id: String)
}
