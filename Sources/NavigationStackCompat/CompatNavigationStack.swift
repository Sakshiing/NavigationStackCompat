import SwiftUI

/// A backwards-compatible navigation stack that works on iOS 14+ / macOS 10.15+.
///
/// On iOS 16+ it uses the native `NavigationStack`. On iOS 14 and iOS 15 it falls back to a
/// chained `NavigationView` / `NavigationLink(isActive:)` implementation.
///
/// You can use it in two styles:
///
/// 1. Pass a destination closure directly.
/// 2. Register destinations inside the view tree with `.compatNavigationDestination(for:)`.
public struct CompatNavigationStack<Route: Hashable, Root: View>: View {
    @ObservedObject private var navigator: CompatNavigator<Route>
    @StateObject private var destinationStore: CompatDestinationStore<Route>
    private let root: Root

    /// Creates a navigation stack whose destinations are registered using
    /// `.compatNavigationDestination(for:destination:)`.
    public init(
        navigator: CompatNavigator<Route>,
        @ViewBuilder root: () -> Root
    ) {
        self.navigator = navigator
        self._destinationStore = StateObject(wrappedValue: CompatDestinationStore())
        self.root = root()
    }

    /// Creates a navigation stack with an inline destination builder.
    public init<Destination: View>(
        navigator: CompatNavigator<Route>,
        @ViewBuilder destination: @escaping (Route) -> Destination,
        @ViewBuilder root: () -> Root
    ) {
        self.navigator = navigator
        self._destinationStore = StateObject(
            wrappedValue: CompatDestinationStore { route in
                AnyView(destination(route))
            }
        )
        self.root = root()
    }

    public var body: some View {
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, *) {
            IOS16NavigationAdapter(
                navigator: navigator,
                destinationStore: destinationStore,
                root: root
            )
        } else {
            IOS14NavigationAdapter(
                navigator: navigator,
                destinationStore: destinationStore,
                root: root
            )
        }
    }
}

@available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, *)
private struct IOS16NavigationAdapter<Route: Hashable, Root: View>: View {
    @ObservedObject var navigator: CompatNavigator<Route>
    @ObservedObject var destinationStore: CompatDestinationStore<Route>
    let root: Root

    var body: some View {
        NavigationStack(path: $navigator.path) {
            root
                .environmentObject(navigator)
                .environmentObject(destinationStore)
                .navigationDestination(for: Route.self) { route in
                    destinationStore.view(for: route)
                        .environmentObject(navigator)
                }
        }
    }
}

private struct IOS14NavigationAdapter<Route: Hashable, Root: View>: View {
    @ObservedObject var navigator: CompatNavigator<Route>
    @ObservedObject var destinationStore: CompatDestinationStore<Route>
    let root: Root

    var body: some View {
        NavigationView {
            IOS14NavigationNode(
                navigator: navigator,
                depth: 0,
                content: AnyView(
                    root
                        .environmentObject(navigator)
                        .environmentObject(destinationStore)
                ),
                destination: { route in
                    AnyView(
                        destinationStore.view(for: route)
                            .environmentObject(navigator)
                    )
                }
            )
        }
        #if os(iOS) || os(tvOS)
        .navigationViewStyle(.stack)
        #endif
    }
}

/// Recursively renders one level of the navigation stack using `NavigationLink(isActive:)`.
private struct IOS14NavigationNode<Route: Hashable>: View {
    @ObservedObject var navigator: CompatNavigator<Route>
    let depth: Int
    let content: AnyView
    let destination: (Route) -> AnyView

    var body: some View {
        content
            .background(hiddenNavigationLink)
    }

    private var hiddenNavigationLink: some View {
        NavigationLink(
            destination: nextNode,
            isActive: isActiveBinding
        ) {
            EmptyView()
        }
        .accessibilityHidden(true)
        .hidden()
    }

    @ViewBuilder
    private var nextNode: some View {
        if let route = routeAtCurrentDepth {
            IOS14NavigationNode(
                navigator: navigator,
                depth: depth + 1,
                content: AnyView(destination(route)),
                destination: destination
            )
        } else {
            EmptyView()
        }
    }

    private var isActiveBinding: Binding<Bool> {
        Binding(
            get: { navigator.path.count > depth },
            set: { isPresented in
                if !isPresented {
                    navigator.truncate(to: depth)
                }
            }
        )
    }

    private var routeAtCurrentDepth: Route? {
        navigator.route(at: depth)
    }
}

final class CompatDestinationStore<Route: Hashable>: ObservableObject {
    private var builder: ((Route) -> AnyView)?

    init(builder: ((Route) -> AnyView)? = nil) {
        self.builder = builder
    }

    func register(_ builder: @escaping (Route) -> AnyView) {
        self.builder = builder
        objectWillChange.send()
    }

    @ViewBuilder
    func view(for route: Route) -> some View {
        if let builder {
            builder(route)
        } else {
            MissingCompatDestinationView(routeDescription: String(describing: route))
        }
    }
}

private struct MissingCompatDestinationView: View {
    let routeDescription: String

    var body: some View {
        VStack(spacing: 12) {
            Text("Missing destination")
                .font(.headline)
            Text(routeDescription)
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
