import XCTest
@testable import NavigationStackCompat

final class CompatPathNavigatorTests: XCTestCase {
    private struct RestorableProfile: CompatPathRestorable {
        let id: Int
    }

    private struct RestorableColor: CompatPathRestorable {
        let name: String
    }

    func testPushMixedValues() {
        let navigator = CompatPathNavigator()

        navigator.push("settings")
        navigator.push(42)

        XCTAssertEqual(navigator.depth, 2)
        XCTAssertEqual(navigator.element(at: 0)?.value(as: String.self), "settings")
        XCTAssertEqual(navigator.element(at: 1)?.value(as: Int.self), 42)
    }

    func testRestorationRoundTrip() throws {
        let navigator = CompatPathNavigator()
        navigator.registerRestorationType(RestorableProfile.self)
        navigator.registerRestorationType(RestorableColor.self)

        try navigator.pushRestorable(RestorableProfile(id: 7))
        try navigator.pushRestorable(RestorableColor(name: "mint"))

        let data = try navigator.encodedRestorationPath()

        let restored = CompatPathNavigator()
        restored.registerRestorationType(RestorableProfile.self)
        restored.registerRestorationType(RestorableColor.self)
        try restored.restorePath(from: data)

        XCTAssertEqual(restored.depth, 2)
        XCTAssertEqual(restored.element(at: 0)?.value(as: RestorableProfile.self), RestorableProfile(id: 7))
        XCTAssertEqual(restored.element(at: 1)?.value(as: RestorableColor.self), RestorableColor(name: "mint"))
    }

    func testRestorationFailsForMissingRegistration() throws {
        let navigator = CompatPathNavigator()
        try navigator.pushRestorable(RestorableProfile(id: 99))
        let data = try navigator.encodedRestorationPath()

        let restored = CompatPathNavigator()

        XCTAssertThrowsError(try restored.restorePath(from: data))
    }
}
