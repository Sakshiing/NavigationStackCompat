import SwiftUI

public extension View {
    func compatPathNavigationDestination<Value: Hashable, Destination: View>(
        for _: Value.Type,
        @ViewBuilder destination: @escaping (Value) -> Destination
    ) -> some View {
        modifier(
            CompatPathNavigationDestinationModifier(
                destination: { value in AnyView(destination(value)) }
            )
        )
    }
}

private struct CompatPathNavigationDestinationModifier<Value: Hashable>: ViewModifier {
    @EnvironmentObject private var destinationStore: CompatPathDestinationStore
    let destination: (Value) -> AnyView

    func body(content: Content) -> some View {
        content
            .background(
                Color.clear
                    .frame(width: 0, height: 0)
                    .onAppear {
                        destinationStore.register(Value.self, builder: destination)
                    }
            )
    }
}
