import Testing
@testable import MCPServerKit

struct ToolHandlerHelpersTests {
    @Test
    func `Compact payload is single line JSON with sorted keys`() {
        let sut = makeSUT()

        let text = sut.encodePayload(ItemPayload(title: "Notebook", count: 2), formatting: .compact)

        #expect(text == #"{"count":2,"title":"Notebook"}"#)
    }

    @Test
    func `Pretty printed payload is indented JSON with sorted keys`() {
        let sut = makeSUT()

        let text = sut.encodePayload(ItemPayload(title: "Notebook", count: 2), formatting: .prettyPrinted)

        #expect(text == "{\n  \"count\" : 2,\n  \"title\" : \"Notebook\"\n}")
    }

    @Test
    func `Unencodable payload produces a fallback error message`() {
        let sut = makeSUT()

        let text = sut.encodePayload(Double.infinity, formatting: .compact)

        #expect(text == #"{"message":"Failed to encode payload"}"#)
    }
}


// MARK: - Test Doubles
extension ToolHandlerHelpersTests {
    struct StubHelpers: ToolHandlerHelpers { }

    struct ItemPayload: Encodable {
        let title: String
        let count: Int
    }
}


// MARK: - SUT
private extension ToolHandlerHelpersTests {
    func makeSUT() -> StubHelpers {
        return StubHelpers()
    }
}
