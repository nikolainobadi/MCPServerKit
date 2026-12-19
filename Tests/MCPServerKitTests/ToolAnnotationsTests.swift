import Testing
import MCP
@testable import MCPServerKit

struct ToolAnnotationsTests {
    @Test(arguments: [true, false])
    func `Annotations convert with their title and every hint`(value: Bool) {
        let sut = ToolAnnotations(title: "Greet User", readOnlyHint: value, destructiveHint: !value, idempotentHint: value, openWorldHint: !value)

        let annotations = sut.mcpAnnotations

        #expect(annotations.title == "Greet User")
        #expect(annotations.readOnlyHint == value)
        #expect(annotations.destructiveHint == !value)
        #expect(annotations.idempotentHint == value)
        #expect(annotations.openWorldHint == !value)
    }

    @Test
    func `Annotations without hints convert to empty annotations`() {
        let sut = ToolAnnotations()

        #expect(sut.mcpAnnotations.isEmpty)
    }
}
