import XCTest
@testable import NavigationStackCompat

final class CompatNavigatorTests: XCTestCase {

    // MARK: - Push

    func testPushSingleRoute() {
        let nav = CompatNavigator<String>()
        nav.push("a")
        XCTAssertEqual(nav.path, ["a"])
    }

    func testPushMultipleRoutes() {
        let nav = CompatNavigator<String>()
        nav.push(contentsOf: ["a", "b", "c"])
        XCTAssertEqual(nav.path, ["a", "b", "c"])
    }

    // MARK: - Pop

    func testPopReturnsLastRoute() {
        let nav = CompatNavigator<String>(path: ["a", "b"])
        let popped = nav.pop()
        XCTAssertEqual(popped, "b")
        XCTAssertEqual(nav.path, ["a"])
    }

    func testPopOnEmptyPathReturnsNil() {
        let nav = CompatNavigator<String>()
        XCTAssertNil(nav.pop())
    }

    func testPopLast() {
        let nav = CompatNavigator<String>(path: ["a", "b", "c", "d"])
        nav.pop(last: 2)
        XCTAssertEqual(nav.path, ["a", "b"])
    }

    func testPopLastClampedToDepth() {
        let nav = CompatNavigator<String>(path: ["a", "b"])
        nav.pop(last: 100)
        XCTAssertEqual(nav.path, [])
    }

    func testPopToRoot() {
        let nav = CompatNavigator<String>(path: ["a", "b", "c"])
        nav.popToRoot()
        XCTAssertTrue(nav.path.isEmpty)
    }

    func testPopToRootOnEmptyIsNoOp() {
        let nav = CompatNavigator<String>()
        nav.popToRoot() // should not crash
        XCTAssertTrue(nav.path.isEmpty)
    }

    func testPopToRoute() {
        let nav = CompatNavigator<String>(path: ["a", "b", "c", "d"])
        nav.pop(to: "b")
        XCTAssertEqual(nav.path, ["a", "b"])
    }

    func testPopToRouteNotInPathIsNoOp() {
        let nav = CompatNavigator<String>(path: ["a", "b"])
        nav.pop(to: "z")
        XCTAssertEqual(nav.path, ["a", "b"])
    }

    // MARK: - Truncate

    func testTruncate() {
        let nav = CompatNavigator<String>(path: ["a", "b", "c"])
        nav.truncate(to: 1)
        XCTAssertEqual(nav.path, ["a"])
    }

    func testTruncateToZero() {
        let nav = CompatNavigator<String>(path: ["a", "b"])
        nav.truncate(to: 0)
        XCTAssertTrue(nav.path.isEmpty)
    }

    func testTruncateBeyondDepthIsNoOp() {
        let nav = CompatNavigator<String>(path: ["a", "b"])
        nav.truncate(to: 10)
        XCTAssertEqual(nav.path, ["a", "b"])
    }

    // MARK: - Replace

    func testReplacePath() {
        let nav = CompatNavigator<String>(path: ["a", "b"])
        nav.replacePath(with: ["x", "y", "z"])
        XCTAssertEqual(nav.path, ["x", "y", "z"])
    }

    // MARK: - Querying

    func testCanPop() {
        let nav = CompatNavigator<String>()
        XCTAssertFalse(nav.canPop)
        nav.push("a")
        XCTAssertTrue(nav.canPop)
    }

    func testDepth() {
        let nav = CompatNavigator<String>(path: ["a", "b", "c"])
        XCTAssertEqual(nav.depth, 3)
    }

    func testRouteAtDepth() {
        let nav = CompatNavigator<String>(path: ["a", "b", "c"])
        XCTAssertEqual(nav.route(at: 0), "a")
        XCTAssertEqual(nav.route(at: 2), "c")
        XCTAssertNil(nav.route(at: 5))
    }
}
