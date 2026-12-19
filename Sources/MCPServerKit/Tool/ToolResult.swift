/// The result returned when a tool is called.
///
/// Use ``text(_:)`` for a result with a single text, or ``init(content:isError:)`` for anything else.
public struct ToolResult: Sendable, Equatable {
    /// The content sent to the client, in order.
    public let content: [Content]

    /// Whether the result reports that the tool failed.
    public let isError: Bool

    /// Creates a tool result.
    ///
    /// - Parameters:
    ///   - content: The content sent to the client, in order.
    ///   - isError: Whether the result reports that the tool failed.
    public init(content: [Content], isError: Bool = false) {
        self.content = content
        self.isError = isError
    }
}

// MARK: - Factories
public extension ToolResult {
    /// Creates a successful result with a single text.
    ///
    /// - Parameter text: The text sent to the client.
    static func text(_ text: String) -> ToolResult {
        return .init(content: [.text(text)])
    }
}

// MARK: - Content
public extension ToolResult {
    /// A piece of content in a tool result.
    ///
    /// Create values with ``text(_:)`` or ``resource(_:)``.
    struct Content: Sendable, Equatable {
        let body: Body
    }
}

public extension ToolResult.Content {
    /// Creates text content.
    ///
    /// - Parameter text: The text sent to the client.
    static func text(_ text: String) -> ToolResult.Content {
        return .init(body: .text(text))
    }

    /// Creates content that embeds a resource.
    ///
    /// - Parameter content: The resource content to embed.
    static func resource(_ content: ResourceContent) -> ToolResult.Content {
        return .init(body: .resource(content))
    }

    /// The text of the content, or `nil` if it embeds a resource.
    var textValue: String? {
        guard case .text(let text) = body else {
            return nil
        }

        return text
    }
}

// MARK: - Dependencies
extension ToolResult.Content {
    enum Body: Sendable, Equatable {
        case text(String)
        case resource(ResourceContent)
    }
}
