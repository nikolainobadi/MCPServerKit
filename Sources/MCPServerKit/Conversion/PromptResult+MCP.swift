internal import MCP

extension PromptResult {
    /// The swift-sdk representation of this result.
    var mcpResult: GetPrompt.Result {
        return .init(messages: messages.map(\.mcpMessage), description: description)
    }
}
