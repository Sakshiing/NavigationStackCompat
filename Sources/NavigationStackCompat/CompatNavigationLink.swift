import SwiftUI

/// A tappable navigation link that pushes a `Route` onto the nearest `CompatNavigationStack`.
///
/// `CompatNavigationLink` must be used inside a `CompatNavigationStack`. It reads the
/// `CompatNavigator` from the environment and calls `navigator.push(_:)` on tap.
///
/// By default the label renders with `.plain` button styling so it looks like a standard
/// list row rather than an accent-colored button. Override with `.buttonStyle(_:)` if needed.
///
/// ```swift
/// CompatNavigationLink(value: Route.settings) {
///     Label("Settings", systemImage: "gear")
/// }
/// ```
public struct CompatNavigationLink<Route: Hashable, Label: View>: View {

    @EnvironmentObject private var navigator: CompatNavigator<Route>

    private let value: Route
    private let label: Label

    /// Creates a navigation link.
    ///
    /// - Parameters:
    ///   - value: The route to push when tapped.
    ///   - label: The view shown as the tappable area.
    public init(
        value: Route,
        @ViewBuilder label: () -> Label
    ) {
        self.value = value
        self.label = label()
    }

    public var body: some View {
        Button {
            navigator.push(value)
        } label: {
            label
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Convenience initialisers

extension CompatNavigationLink where Label == Text {
    /// Creates a navigation link with a plain text label.
    public init(_ title: some StringProtocol, value: Route) {
        self.init(value: value) { Text(title) }
    }
}

extension CompatNavigationLink where Label == SwiftUI.Label<Text, Image> {
    /// Creates a navigation link with a `Label` (text + SF Symbol).
    public init(_ title: some StringProtocol, systemImage: String, value: Route) {
        self.init(value: value) {
            SwiftUI.Label(title, systemImage: systemImage)
        }
    }
}
