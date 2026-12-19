internal import MCP

extension ToolResult {
    /// The swift-sdk representation of this result.
    var mcpResult: CallTool.Result {
        return .init(content: content.map(\.mcpContent), isError: isError)
    }
}

extension ToolResult.Content {
    /// The swift-sdk representation of this content.
    var mcpContent: Tool.Content {
        switch body {
        case .text(let text):
            return .text(text)
        case .resource(let content):
            return .resource(content.mcpContent)
        }
    }
}
