import SwiftUI

public struct CompatNavigationPathStack<Root: View>: View {
    @ObservedObject private var navigator: CompatPathNavigator
    @StateObject private var destinationStore = CompatPathDestinationStore()
    private let root: Root

    public init(
        navigator: CompatPathNavigator,
        @ViewBuilder root: () -> Root
    ) {
        self.navigator = navigator
        self.root = root()
    }

    public var body: some View {
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, *) {
            NavigationStack(path: $navigator.path) {
                root
                    .environmentObject(navigator)
                    .environmentObject(destinationStore)
                    .navigationDestination(for: CompatPathElement.self) { element in
                        destinationStore.view(for: element)
                            .environmentObject(navigator)
                    }
            }
        } else {
            NavigationView {
                CompatPathNavigationNode(
                    navigator: navigator,
                    depth: 0,
                    content: AnyView(
                        root
                            .environmentObject(navigator)
                            .environmentObject(destinationStore)
                    ),
                    destination: { element in
                        AnyView(
                            destinationStore.view(for: element)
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
}

private struct CompatPathNavigationNode: View {
    @ObservedObject var navigator: CompatPathNavigator
    let depth: Int
    let content: AnyView
    let destination: (CompatPathElement) -> AnyView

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
        if let element = navigator.element(at: depth) {
            CompatPathNavigationNode(
                navigator: navigator,
                depth: depth + 1,
                content: AnyView(destination(element)),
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
}

final class CompatPathDestinationStore: ObservableObject {
    private var builders: [String: (CompatPathElement) -> AnyView] = [:]

    func register<Value: Hashable>(_ type: Value.Type, builder: @escaping (Value) -> AnyView) {
        builders[String(reflecting: Value.self)] = { element in
            guard let value: Value = element.value(as: Value.self) else {
                return AnyView(CompatMissingPathDestinationView(typeName: element.typeName))
            }
            return builder(value)
        }
        objectWillChange.send()
    }

    @ViewBuilder
    func view(for element: CompatPathElement) -> some View {
        if let builder = builders[element.typeName] {
            builder(element)
        } else {
            CompatMissingPathDestinationView(typeName: element.typeName)
        }
    }
}

private struct CompatMissingPathDestinationView: View {
    let typeName: String

    var body: some View {
        VStack(spacing: 12) {
            Text("Missing destination")
                .font(.headline)
            Text(typeName)
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
