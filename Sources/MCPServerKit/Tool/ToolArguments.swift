internal import MCP
import Foundation

/// The arguments a client sent with a tool call.
///
/// Read single arguments with methods such as ``requireString(_:)``, or decode all of them
/// into a type with ``decode(_:)``. Arguments are not validated against the tool's input schema.
public struct ToolArguments: Sendable {
    let values: [String: Value]

    /// Creates arguments from the SDK's values, treating `nil` as empty.
    init(values: [String: Value]?) {
        self.values = values ?? [:]
    }
}

// MARK: - Creation
public extension ToolArguments {
    /// Creates empty arguments.
    init() {
        self.init(values: nil)
    }

    /// Creates arguments from an encodable value, which is useful when testing a handler.
    ///
    /// - Parameter source: A value that encodes to a JSON object, such as a dictionary or a struct.
    /// - Throws: An error if `source` can't be encoded, or doesn't encode to a JSON object.
    init(encoding source: some Encodable) throws {
        let data = try JSONEncoder().encode(source)

        self.init(values: try JSONDecoder().decode([String: Value].self, from: data))
    }
}

// MARK: - Reading
public extension ToolArguments {
    /// Whether the client sent the argument, even if its value is null.
    ///
    /// Use this to tell an absent argument from one with the wrong type.
    func contains(_ key: String) -> Bool {
        return values[key] != nil
    }

    /// Returns a text argument.
    ///
    /// - Throws: ``ToolArgumentError/missingOrInvalid(_:)`` if the argument is absent or isn't text.
    func requireString(_ key: String) throws -> String {
        guard let value = optionalString(key) else {
            throw ToolArgumentError.missingOrInvalid(key)
        }

        return value
    }

    /// Returns a text argument, or `nil` if it is absent or isn't text.
    func optionalString(_ key: String) -> String? {
        return values[key]?.stringValue
    }

    /// Returns a boolean argument.
    ///
    /// - Throws: ``ToolArgumentError/missingOrInvalid(_:)`` if the argument is absent or isn't a boolean.
    func requireBool(_ key: String) throws -> Bool {
        guard let value = values[key]?.boolValue else {
            throw ToolArgumentError.missingOrInvalid(key)
        }

        return value
    }

    /// Returns an integer argument, or `nil` if it is absent or isn't a whole number that fits in `Int`.
    ///
    /// A whole number sent as a decimal, such as `3.0`, is accepted.
    func optionalInt(_ key: String) -> Int? {
        guard let value = values[key] else {
            return nil
        }

        return value.intValue ?? value.doubleValue.flatMap { Int(exactly: $0) }
    }

    /// Decodes all the arguments into a type.
    ///
    /// - Throws: ``ToolArgumentError/decodingError(_:)`` if the arguments don't match `type`.
    func decode<T: Decodable>(_ type: T.Type) throws -> T {
        do {
            let data = try JSONEncoder().encode(values)

            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw ToolArgumentError.decodingError(error)
        }
    }
}
