internal import MCP

/// A protocol representing a logical group of MCP prompts.
///
/// Conforming types build the results for the prompts described by their `PromptType` enum.
/// Every case of that enum is registered as a prompt, and requests are routed to the module by name.
public protocol PromptModule: Sendable {
    /// The enum type describing the prompts owned by this module.
    associatedtype PromptType: MCPPromptDescriptor

    /// Returns the prompt result for a resolved prompt.
    ///
    /// - Parameters:
    ///   - prompt: The resolved prompt descriptor.
    ///   - arguments: Optional arguments passed to the prompt.
    /// - Returns: The prompt result containing description and messages.
    func prompt(_ prompt: PromptType, arguments: [String: String]?) -> PromptResult
}

// MARK: - Registration
extension PromptModule {
    /// The prompts owned by this module, derived from `PromptType.allCases`.
    var prompts: [Prompt] {
        return PromptType.allCases.map(\.prompt)
    }

    /// Resolves a prompt name to its corresponding `PromptType` case.
    ///
    /// - Parameter name: The prompt name to resolve.
    /// - Returns: The matching `PromptType` case.
    ///
    /// - Precondition: `PromptRegistrar` guarantees that this method is only called
    ///   with names owned by this module. A mismatch indicates a programmer error.
    func resolvePrompt(from name: String) -> PromptType {
        guard let prompt = PromptType(name: name) else {
            fatalError("PromptRegistrar routed unknown name '\(name)' to \(Self.self)")
        }
        
        return prompt
    }

    /// Resolves the name and delegates to `prompt(_:arguments:)`.
    ///
    /// - Parameters:
    ///   - name: The name of a prompt owned by this module.
    ///   - arguments: Optional arguments passed to the prompt.
    /// - Returns: The prompt result containing description and messages.
    func getPrompt(name: String, arguments: [String: String]?) -> PromptResult {
        let prompt = resolvePrompt(from: name)
        
        return self.prompt(prompt, arguments: arguments)
    }
}
