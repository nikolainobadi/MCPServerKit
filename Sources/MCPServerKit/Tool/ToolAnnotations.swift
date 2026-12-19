/// Hints that describe how a tool behaves.
///
/// Clients may use these hints to present a tool or to decide when to ask for confirmation.
/// A `nil` hint isn't sent, and the client then assumes the default noted on each property.
public struct ToolAnnotations: Sendable, Equatable {
    /// A human-readable title for the tool.
    public let title: String?

    /// Whether the tool leaves its environment unmodified. Clients assume `false` by default.
    public let readOnlyHint: Bool?

    /// Whether the tool may perform destructive updates, rather than only additive ones.
    ///
    /// Meaningful only for a tool that isn't read-only. Clients assume `true` by default.
    public let destructiveHint: Bool?

    /// Whether repeated calls with the same arguments have no additional effect.
    ///
    /// Meaningful only for a tool that isn't read-only. Clients assume `false` by default.
    public let idempotentHint: Bool?

    /// Whether the tool may interact with external entities, such as the web. Clients assume `true` by default.
    public let openWorldHint: Bool?

    /// Creates tool annotations.
    ///
    /// - Parameters:
    ///   - title: A human-readable title for the tool.
    ///   - readOnlyHint: Whether the tool leaves its environment unmodified.
    ///   - destructiveHint: Whether the tool may perform destructive updates.
    ///   - idempotentHint: Whether repeated calls with the same arguments have no additional effect.
    ///   - openWorldHint: Whether the tool may interact with external entities.
    public init(title: String? = nil, readOnlyHint: Bool? = nil, destructiveHint: Bool? = nil, idempotentHint: Bool? = nil, openWorldHint: Bool? = nil) {
        self.title = title
        self.readOnlyHint = readOnlyHint
        self.destructiveHint = destructiveHint
        self.idempotentHint = idempotentHint
        self.openWorldHint = openWorldHint
    }
}
