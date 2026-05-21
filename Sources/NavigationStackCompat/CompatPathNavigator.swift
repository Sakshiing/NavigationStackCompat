import Foundation
import Combine

public protocol CompatPathRestorable: Hashable, Codable {}

public struct CompatPathElement: Hashable {
    fileprivate let box: any CompatPathBox
    public let typeName: String
    fileprivate let restorationPayload: Data?

    public init<Value: Hashable>(_ value: Value) {
        self.box = CompatConcretePathBox(value: value)
        self.typeName = String(reflecting: Value.self)
        self.restorationPayload = nil
    }

    fileprivate init<Value: Hashable>(value: Value, restorationPayload: Data?) {
        self.box = CompatConcretePathBox(value: value)
        self.typeName = String(reflecting: Value.self)
        self.restorationPayload = restorationPayload
    }

    public func value<Value>(as _: Value.Type = Value.self) -> Value? {
        box.unbox(Value.self)
    }

    public static func == (lhs: CompatPathElement, rhs: CompatPathElement) -> Bool {
        lhs.box.isEqual(to: rhs.box)
    }

    public func hash(into hasher: inout Hasher) {
        box.hash(into: &hasher)
    }
}

private protocol CompatPathBox {
    func isEqual(to other: any CompatPathBox) -> Bool
    func hash(into hasher: inout Hasher)
    func unbox<Value>(_ type: Value.Type) -> Value?
}

private struct CompatConcretePathBox<Value: Hashable>: CompatPathBox {
    let value: Value

    func isEqual(to other: any CompatPathBox) -> Bool {
        guard let otherValue: Value = other.unbox(Value.self) else {
            return false
        }
        return value == otherValue
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }

    func unbox<T>(_ type: T.Type) -> T? {
        value as? T
    }
}

private struct CompatSerializedPathElement: Codable, Equatable {
    let typeName: String
    let payloadBase64: String
}

public enum CompatPathRestorationError: Error, LocalizedError {
    case missingPayload(typeName: String)
    case unregisteredType(typeName: String)
    case invalidPayload(typeName: String)

    public var errorDescription: String? {
        switch self {
        case .missingPayload(let typeName):
            return "No restoration payload was stored for \(typeName)."
        case .unregisteredType(let typeName):
            return "No restoration type was registered for \(typeName)."
        case .invalidPayload(let typeName):
            return "The stored restoration payload for \(typeName) could not be decoded."
        }
    }
}

public final class CompatPathNavigator: ObservableObject {
    @Published public var path: [CompatPathElement]

    private var decoders: [String: (Data) throws -> CompatPathElement] = [:]

    public init(path: [CompatPathElement] = []) {
        self.path = path
    }

    public var canPop: Bool { !path.isEmpty }
    public var depth: Int { path.count }

    public func element(at depth: Int) -> CompatPathElement? {
        path.indices.contains(depth) ? path[depth] : nil
    }

    public func push<Value: Hashable>(_ value: Value) {
        path.append(CompatPathElement(value))
    }

    public func pushRestorable<Value: CompatPathRestorable>(_ value: Value) throws {
        let payload = try JSONEncoder().encode(value)
        path.append(CompatPathElement(value: value, restorationPayload: payload))
    }

    public func push(contentsOf values: [CompatPathElement]) {
        path.append(contentsOf: values)
    }

    @discardableResult
    public func pop() -> CompatPathElement? {
        path.popLast()
    }

    public func pop(last count: Int) {
        let safeCount = max(0, min(count, path.count))
        path.removeLast(safeCount)
    }

    public func popToRoot() {
        guard !path.isEmpty else { return }
        path.removeAll()
    }

    public func replacePath(with newPath: [CompatPathElement]) {
        path = newPath
    }

    public func truncate(to count: Int) {
        let bounded = max(0, count)
        guard path.count > bounded else { return }
        path = Array(path.prefix(bounded))
    }

    public func registerRestorationType<Value: CompatPathRestorable>(_ type: Value.Type) {
        let key = String(reflecting: Value.self)
        decoders[key] = { data in
            do {
                let value = try JSONDecoder().decode(Value.self, from: data)
                return CompatPathElement(value: value, restorationPayload: data)
            } catch {
                throw CompatPathRestorationError.invalidPayload(typeName: key)
            }
        }
    }

    public func encodedRestorationPath() throws -> Data {
        let serialized = try path.map { element -> CompatSerializedPathElement in
            guard let payload = element.restorationPayload else {
                throw CompatPathRestorationError.missingPayload(typeName: element.typeName)
            }
            return CompatSerializedPathElement(
                typeName: element.typeName,
                payloadBase64: payload.base64EncodedString()
            )
        }
        return try JSONEncoder().encode(serialized)
    }

    public func restorationJSONString() throws -> String {
        let data = try encodedRestorationPath()
        return String(data: data, encoding: .utf8) ?? "[]"
    }

    public func restorePath(from data: Data) throws {
        let serialized = try JSONDecoder().decode([CompatSerializedPathElement].self, from: data)
        let restored = try serialized.map { item -> CompatPathElement in
            guard let decoder = decoders[item.typeName] else {
                throw CompatPathRestorationError.unregisteredType(typeName: item.typeName)
            }
            guard let payload = Data(base64Encoded: item.payloadBase64) else {
                throw CompatPathRestorationError.invalidPayload(typeName: item.typeName)
            }
            return try decoder(payload)
        }
        path = restored
    }

    public func restorePath(from jsonString: String) throws {
        try restorePath(from: Data(jsonString.utf8))
    }
}
