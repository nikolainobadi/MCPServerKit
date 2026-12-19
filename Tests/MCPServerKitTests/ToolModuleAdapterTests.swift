import Testing
import MCP
@testable import MCPServerKit

struct ToolModuleAdapterTests {
    @Test
    func `Adapter exposes one tool per descriptor case`() {
        let sut = makeSUT(shouldThrow: false).sut

        #expect(sut.tools.map(\.name) == ["greet_user", "farewell_user"])
    }

    @Test
    func `Tool call reaches the handler as the matching descriptor`() async throws {
        let (sut, handler) = makeSUT(shouldThrow: false)

        _ = try await sut.handle(.init(name: "farewell_user", arguments: nil))

        #expect(handler.receivedDescriptor == .farewell)
    }

    @Test
    func `Tool call passes its arguments to the handler`() async throws {
        let arguments: [String: Value] = ["name": .string("Ada")]
        let (sut, handler) = makeSUT(shouldThrow: false)

        _ = try await sut.handle(.init(name: "greet_user", arguments: arguments))

        #expect(handler.receivedArguments == arguments)
    }

    @Test
    func `Tool call returns the converted handler result`() async throws {
        let sut = makeSUT(shouldThrow: false).sut

        let result = try await sut.handle(.init(name: "greet_user", arguments: nil))

        #expect(result == .init(content: [.text("done")], isError: true))
    }

    @Test
    func `Handler failures propagate to the caller`() async {
        let sut = makeSUT(shouldThrow: true).sut

        await #expect(throws: MockDelegate.StubError.self) {
            try await sut.handle(.init(name: "greet_user", arguments: nil))
        }
    }
}


// MARK: - Test Doubles
extension ToolModuleAdapterTests {
    enum StubToolDescriptor: CaseIterable, MCPToolDescriptor {
        case greet
        case farewell

        var name: String {
            switch self {
            case .greet:
                return "greet_user"
            case .farewell:
                return "farewell_user"
            }
        }

        var description: String? { nil }
        var inputSchema: Schema { .object([:]) }
        var annotations: ToolAnnotations { .init() }
    }

    final class MockDelegate: ToolHandler, @unchecked Sendable {
        typealias Descriptor = StubToolDescriptor

        struct StubError: Error { }

        static let result = ToolResult(content: [.text("done")], isError: true)

        private let shouldThrow: Bool
        private(set) var receivedDescriptor: StubToolDescriptor?
        private(set) var receivedArguments: [String: Value] = [:]

        init(shouldThrow: Bool) {
            self.shouldThrow = shouldThrow
        }

        func handle(_ descriptor: StubToolDescriptor, arguments: ToolArguments) async throws -> ToolResult {
            receivedDescriptor = descriptor
            receivedArguments = arguments.values

            if shouldThrow {
                throw StubError()
            }

            return Self.result
        }
    }
}


// MARK: - SUT
private extension ToolModuleAdapterTests {
    func makeSUT(shouldThrow: Bool) -> (sut: ToolModuleAdapter<MockDelegate>, handler: MockDelegate) {
        let handler = MockDelegate(shouldThrow: shouldThrow)
        let sut = ToolModuleAdapter(handler: handler)
        return (sut, handler)
    }
}
