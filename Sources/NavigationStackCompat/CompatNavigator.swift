import Foundation
import Combine
 
/// A type-safe navigation controller for `CompatNavigationStack`.
///
/// Create one instance per navigation stack, typically as a `@StateObject` on your root view.
///
/// ```swift
/// @StateObject private var navigator = CompatNavigator<Route>()
/// ```
public final class CompatNavigator<Route: Hashable>: ObservableObject {
 
    /// The current navigation path. Modify directly or use the convenience methods below.
    @Published public var path: [Route]
 
    /// Creates a navigator, optionally pre-seeded with a path.
    public init(path: [Route] = []) {
        self.path = path
    }
 
    // MARK: - Querying
 
    /// `true` when there is at least one route on the stack (i.e. pop is possible).
    public var canPop: Bool { !path.isEmpty }
 
    /// The number of routes currently on the stack (not counting the root).
    public var depth: Int { path.count }
 
    /// Returns the route at the given depth, or `nil` if out of range.
    public func route(at depth: Int) -> Route? {
        path.indices.contains(depth) ? path[depth] : nil
    }
 
    // MARK: - Pushing
 
    /// Pushes a single route onto the stack.
    public func push(_ route: Route) {
        path.append(route)
    }
 
    /// Pushes multiple routes onto the stack in order.
    public func push(contentsOf routes: [Route]) {
        path.append(contentsOf: routes)
    }
 
    // MARK: - Popping
 
    /// Pops the top-most route and returns it, or returns `nil` if the stack is empty.
    @discardableResult
    public func pop() -> Route? {
        path.popLast()
    }
 
    /// Pops the last `count` routes. Silently clamps to the actual stack depth.
    public func pop(last count: Int) {
        let safeCount = max(0, min(count, path.count))
        path.removeLast(safeCount)
    }
 
    /// Pops all routes, returning to the root.
    public func popToRoot() {
        guard !path.isEmpty else { return }
        path.removeAll()
    }
 
    /// Pops to the last occurrence of `route` (inclusive), keeping it on the stack.
    /// Does nothing if the route is not in the path.
    public func pop(to route: Route) {
        guard let index = path.lastIndex(of: route) else { return }
        path = Array(path.prefix(index + 1))
    }
 
    // MARK: - Replacing
 
    /// Replaces the entire path with `newPath`.
    public func replacePath(with newPath: [Route]) {
        path = newPath
    }
 
    /// Truncates the path to at most `count` entries.
    /// Passing `0` is equivalent to `popToRoot()`.
    public func truncate(to count: Int) {
        let bounded = max(0, count)
        guard path.count > bounded else { return }
        path = Array(path.prefix(bounded))
    }
}
