import Testing
import Logging
import Foundation
import MCP
@testable import MCPServerKit

struct InitializeHandshakeTests {
    @Test(arguments: [
        [String: Value](),
        ["experimental": Value.object(["codex/auth-change": .object([:])])],
        ["experimental": Value.object(["openai/visibility": .object(["enabled": .bool(true)])]), "extensions": Value.object(["io.modelcontextprotocol/ui": .object(["mimeTypes": .array([.string("text/html")])])])],
        ["experimental": Value.object(["example/name": .string("value")])]
    ])
    func `Server completes the handshake for any client capabilities`(capabilities: [String: Value]) async throws {
        let transport = MockTransport()
        let server = try await startServer(on: transport)
        await transport.deliver(initializeMessage(id: .int(1), capabilities: capabilities))

        let response = try decoded(try #require(await transport.nextSent()))
        await server.stop()

        #expect(response["result"] != nil)
    }

    @Test
    func `Server lists tools after a handshake with object-valued experimental capabilities`() async throws {
        let transport = MockTransport()
        let server = try await startServer(on: transport)
        await transport.deliver(initializeMessage(id: .int(1), capabilities: ["experimental": .object(["a": .object([:])])]))
        _ = await transport.nextSent()
        await transport.deliver(Data(#"{"jsonrpc":"2.0","id":2,"method":"tools/list"}"#.utf8))

        let response = try decoded(try #require(await transport.nextSent()))
        await server.stop()

        #expect(response["result"] != nil)
    }
}


// MARK: - Test Doubles
extension InitializeHandshakeTests {
    actor MockTransport: Transport {
        private let incoming = AsyncThrowingStream<Data, Error>.makeStream()
        private let sent = AsyncStream<Data>.makeStream()
        private var sentIterator: AsyncStream<Data>.Iterator?

        nonisolated let logger = Logger(label: "test", factory: { _ in SwiftLogNoOpLogHandler() })

        func connect() async throws { }

        func disconnect() async { }

        func send(_ data: Data, options: TransportSendOptions) async throws {
            sent.continuation.yield(data)
        }

        func receive() -> AsyncThrowingStream<Data, Error> {
            return incoming.stream
        }

        func deliver(_ data: Data) {
            incoming.continuation.yield(data)
        }

        func nextSent() async -> Data? {
            var iterator = sentIterator ?? sent.stream.makeAsyncIterator()
            let data = await iterator.next(isolation: self)
            sentIterator = iterator
            return data
        }
    }
}


// MARK: - Helpers
private extension InitializeHandshakeTests {
    func initializeMessage(id: Value, capabilities: [String: Value]) -> Data {
        let message: [String: Value] = [
            "jsonrpc": .string("2.0"),
            "id": id,
            "method": .string("initialize"),
            "params": .object([
                "protocolVersion": .string("2025-11-25"),
                "capabilities": .object(capabilities),
                "clientInfo": .object(["name": .string("test"), "version": .string("1.0.0")])
            ])
        ]
        return try! JSONEncoder().encode(message)
    }

    func decoded(_ data: Data) throws -> [String: Value] {
        return try JSONDecoder().decode([String: Value].self, from: data)
    }

    func startServer(on transport: any Transport) async throws -> Server {
        let server = Server(
            name: "test",
            version: "1.0.0",
            instructions: nil,
            capabilities: .init(logging: nil, prompts: nil, resources: nil, tools: .init(listChanged: false)),
            configuration: .default
        )
        await server.setHandler(for: ListTools.self) { _, _ in
            return ListTools.Result(tools: [])
        }
        try await server.start(transport: transport)
        return server
    }
}
