internal import MCP

extension PromptMessage {
    /// The swift-sdk representation of this message.
    var mcpMessage: Prompt.Message {
        switch role {
        case .user:
            return .user(.text(text))
        case .assistant:
            return .assistant(.text(text))
        }
    }
}
