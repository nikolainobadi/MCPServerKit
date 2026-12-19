internal import MCP

extension PromptArgument {
    /// The swift-sdk representation of this argument.
    var mcpArgument: Prompt.Argument {
        return .init(name: name, description: description, isRequired: isRequired)
    }
}
