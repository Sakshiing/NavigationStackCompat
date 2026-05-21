import SwiftUI

/// Registers destinations within a `CompatNavigationStack`, similar to SwiftUI's
/// `navigationDestination(for:destination:)`.
///
/// Example:
///
/// ```swift
/// CompatNavigationStack(navigator: navigator) {
///     HomeView()
///         .compatNavigationDestination(for: Route.self) { route in
///             switch route {
///             case .settings:
///                 SettingsView()
///             case .profile(let id):
///                 ProfileView(id: id)
///             }
///         }
/// }
/// ```
public extension View {
    func compatNavigationDestination<Route: Hashable, Destination: View>(
        for _: Route.Type,
        @ViewBuilder destination: @escaping (Route) -> Destination
    ) -> some View {
        modifier(
            CompatNavigationDestinationModifier<Route>(
                destination: { route in AnyView(destination(route)) }
            )
        )
    }
}

private struct CompatNavigationDestinationModifier<Route: Hashable>: ViewModifier {
    @EnvironmentObject private var destinationStore: CompatDestinationStore<Route>
    let destination: (Route) -> AnyView

    func body(content: Content) -> some View {
        content
            .background(
                CompatDestinationRegistrationView(
                    destinationStore: destinationStore,
                    destination: destination
                )
            )
    }
}

private struct CompatDestinationRegistrationView<Route: Hashable>: View {
    @ObservedObject var destinationStore: CompatDestinationStore<Route>
    let destination: (Route) -> AnyView

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .onAppear {
                destinationStore.register(destination)
            }
    }
}
