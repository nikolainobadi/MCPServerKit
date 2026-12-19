/// A message in a prompt result.
///
/// Create values with ``user(_:)`` or ``assistant(_:)``.
public struct PromptMessage: Sendable, Equatable {
    /// The text of the message.
    public let text: String

    let role: Role
}

// MARK: - Factories
public extension PromptMessage {
    /// Creates a message from the user.
    ///
    /// - Parameter text: The text of the message.
    static func user(_ text: String) -> PromptMessage {
        return .init(text: text, role: .user)
    }

    /// Creates a message from the assistant.
    ///
    /// - Parameter text: The text of the message.
    static func assistant(_ text: String) -> PromptMessage {
        return .init(text: text, role: .assistant)
    }
}

// MARK: - Dependencies
extension PromptMessage {
    enum Role: Sendable, Equatable {
        case user
        case assistant
    }
}
