import Foundation

/// The content returned when a resource is read.
///
/// Create values with ``text(_:uri:mimeType:)`` or ``binary(_:uri:mimeType:)``.
public struct ResourceContent: Sendable, Equatable {
    /// The URI of the resource the content belongs to.
    public let uri: String

    /// The MIME type of the content, if known.
    public let mimeType: String?

    let body: Body
}

// MARK: - Factories
public extension ResourceContent {
    /// Creates text content.
    ///
    /// - Parameters:
    ///   - text: The text of the resource.
    ///   - uri: The URI of the resource.
    ///   - mimeType: The MIME type of the text, if known.
    static func text(_ text: String, uri: String, mimeType: String? = nil) -> ResourceContent {
        return .init(uri: uri, mimeType: mimeType, body: .text(text))
    }

    /// Creates binary content.
    ///
    /// - Parameters:
    ///   - data: The raw bytes of the resource. They are base64-encoded when sent to the client.
    ///   - uri: The URI of the resource.
    ///   - mimeType: The MIME type of the data, if known.
    static func binary(_ data: Data, uri: String, mimeType: String? = nil) -> ResourceContent {
        return .init(uri: uri, mimeType: mimeType, body: .binary(data))
    }
}

// MARK: - Values
public extension ResourceContent {
    /// The text of the resource, or `nil` if the content is binary.
    var textValue: String? {
        guard case .text(let text) = body else {
            return nil
        }

        return text
    }
}

// MARK: - Dependencies
extension ResourceContent {
    enum Body: Sendable, Equatable {
        case text(String)
        case binary(Data)
    }
}
