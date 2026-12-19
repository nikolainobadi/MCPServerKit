import Testing
import MCP
@testable import MCPServerKit

struct PromptConversionTests {
    @Test(arguments: [true, false])
    func `Argument converts with its description and requirement`(isRequired: Bool) {
        let sut = PromptArgument(name: "language", description: "Programming language", isRequired: isRequired)

        #expect(sut.mcpArgument == .init(name: "language", description: "Programming language", isRequired: isRequired))
    }

    @Test
    func `Argument is optional and undescribed by default`() {
        let sut = PromptArgument(name: "language")

        #expect(sut.mcpArgument == .init(name: "language", description: nil, isRequired: false))
    }

    @Test
    func `User message converts with the user role`() {
        let sut = PromptMessage.user("Hello")

        #expect(sut.mcpMessage == .init(role: .user, content: .text("Hello")))
    }

    @Test
    func `Assistant message converts with the assistant role`() {
        let sut = PromptMessage.assistant("Hello")

        #expect(sut.mcpMessage == .init(role: .assistant, content: .text("Hello")))
    }

    @Test(arguments: ["Greeting", nil])
    func `Result converts with its description and messages in order`(description: String?) {
        let sut = PromptResult(messages: [.user("Hi"), .assistant("Hello")], description: description)

        let result = sut.mcpResult

        #expect(result.description == description)
        #expect(result.messages == [.user(.text("Hi")), .assistant(.text("Hello"))])
    }
}
