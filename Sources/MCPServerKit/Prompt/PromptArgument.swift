/// An argument accepted by a prompt.
public struct PromptArgument: Sendable, Equatable {
    /// The argument name.
    public let name: String

    /// A human-readable description of the argument, if any.
    public let description: String?

    /// Whether the client must provide the argument.
    public let isRequired: Bool

    /// Creates a prompt argument.
    ///
    /// - Parameters:
    ///   - name: The argument name.
    ///   - description: A human-readable description of the argument.
    ///   - isRequired: Whether the client must provide the argument.
    public init(name: String, description: String? = nil, isRequired: Bool = false) {
        self.name = name
        self.description = description
        self.isRequired = isRequired
    }
}
