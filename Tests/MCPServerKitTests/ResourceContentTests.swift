import Testing
import Foundation
import MCP
@testable import MCPServerKit

struct ResourceContentTests {
    @Test
    func `Text content exposes its text`() {
        let sut = ResourceContent.text("Hello", uri: "docs://guide")

        #expect(sut.textValue == "Hello")
    }

    @Test
    func `Binary content has no text`() {
        let sut = ResourceContent.binary(Data([0xFF, 0x00]), uri: "docs://image")

        #expect(sut.textValue == nil)
    }
}


// MARK: - Conversion
extension ResourceContentTests {
    @Test(arguments: ["text/markdown", nil])
    func `Text content converts with its URI and MIME type`(mimeType: String?) {
        let sut = ResourceContent.text("Hello", uri: "docs://guide", mimeType: mimeType)

        #expect(sut.mcpContent == .init(uri: "docs://guide", body: .text("Hello"), mimeType: mimeType))
    }

    @Test(arguments: ["image/png", nil])
    func `Binary content converts with its URI and MIME type`(mimeType: String?) {
        let data = Data([0xFF, 0x00])
        let sut = ResourceContent.binary(data, uri: "docs://image", mimeType: mimeType)

        #expect(sut.mcpContent == .init(uri: "docs://image", body: .blob(data), mimeType: mimeType))
    }
}
