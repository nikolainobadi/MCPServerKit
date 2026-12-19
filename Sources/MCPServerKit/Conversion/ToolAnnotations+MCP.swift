internal import MCP

extension ToolAnnotations {
    /// The swift-sdk representation of these annotations.
    var mcpAnnotations: Tool.Annotations {
        return .init(title: title, readOnlyHint: readOnlyHint, destructiveHint: destructiveHint, idempotentHint: idempotentHint, openWorldHint: openWorldHint)
    }
}
