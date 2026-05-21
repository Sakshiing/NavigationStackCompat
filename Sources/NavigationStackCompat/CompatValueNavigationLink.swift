import SwiftUI

public struct CompatValueNavigationLink<Value: Hashable, Label: View>: View {
    @EnvironmentObject private var navigator: CompatPathNavigator

    private let value: Value
    private let label: Label

    public init(
        value: Value,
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

/// A value navigation link that stores restoration data for `CompatPathRestorable` values.
///
/// Use this inside `CompatNavigationPathStack` when the value should participate in
/// `CompatPathNavigator` state restoration.
public struct CompatRestorableNavigationLink<Value: CompatPathRestorable, Label: View>: View {
    @EnvironmentObject private var navigator: CompatPathNavigator

    private let value: Value
    private let label: Label

    public init(
        value: Value,
        @ViewBuilder label: () -> Label
    ) {
        self.value = value
        self.label = label()
    }

    public var body: some View {
        Button {
            try? navigator.pushRestorable(value)
        } label: {
            label
        }
        .buttonStyle(.plain)
    }
}

extension CompatValueNavigationLink where Label == Text {
    public init(_ title: some StringProtocol, value: Value) {
        self.init(value: value) { Text(title) }
    }
}

extension CompatValueNavigationLink where Label == SwiftUI.Label<Text, Image> {
    public init(_ title: some StringProtocol, systemImage: String, value: Value) {
        self.init(value: value) {
            SwiftUI.Label(title, systemImage: systemImage)
        }
    }
}

extension CompatRestorableNavigationLink where Label == Text {
    public init(_ title: some StringProtocol, value: Value) {
        self.init(value: value) { Text(title) }
    }
}

extension CompatRestorableNavigationLink where Label == SwiftUI.Label<Text, Image> {
    public init(_ title: some StringProtocol, systemImage: String, value: Value) {
        self.init(value: value) {
            SwiftUI.Label(title, systemImage: systemImage)
        }
    }
}
