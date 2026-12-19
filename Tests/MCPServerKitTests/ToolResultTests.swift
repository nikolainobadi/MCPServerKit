import Testing
import MCP
@testable import MCPServerKit

struct ToolResultTests {
    @Test
    func `Text result is a success with a single text`() {
        let sut = ToolResult.text("done")

        #expect(sut == ToolResult(content: [.text("done")], isError: false))
    }

    @Test
    func `Text content exposes its text`() {
        let sut = ToolResult.Content.text("done")

        #expect(sut.textValue == "done")
    }

    @Test
    func `Resource content has no text of its own`() {
        let sut = ToolResult.Content.resource(.text("Hello", uri: "docs://guide"))

        #expect(sut.textValue == nil)
    }
}


// MARK: - Conversion
extension ToolResultTests {
    @Test
    func `Text content converts with its text`() {
        let sut = ToolResult.Content.text("done")

        #expect(sut.mcpContent == .text("done"))
    }

    @Test
    func `Resource content converts with its embedded resource`() {
        let sut = ToolResult.Content.resource(.text("Hello", uri: "docs://guide", mimeType: "text/markdown"))

        #expect(sut.mcpContent == .resource(.text("Hello", uri: "docs://guide", mimeType: "text/markdown")))
    }

    @Test
    func `Result converts its content in order`() {
        let sut = ToolResult(content: [.text("first"), .resource(.text("Hello", uri: "docs://guide")), .text("last")])

        #expect(sut.mcpResult.content == [.text("first"), .resource(.text("Hello", uri: "docs://guide")), .text("last")])
    }

    @Test(arguments: [true, false])
    func `Result converts with its error flag`(isError: Bool) {
        let sut = ToolResult(content: [.text("done")], isError: isError)

        #expect(sut.mcpResult.isError == isError)
    }
}
