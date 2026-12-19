/// The result returned when a prompt is requested.
public struct PromptResult: Sendable, Equatable {
    /// The messages that make up the prompt.
    public let messages: [PromptMessage]

    /// A human-readable description of the prompt, if any.
    public let description: String?

    /// Creates a prompt result.
    ///
    /// - Parameters:
    ///   - messages: The messages that make up the prompt.
    ///   - description: A human-readable description of the prompt.
    public init(messages: [PromptMessage], description: String? = nil) {
        self.messages = messages
        self.description = description
    }
}
