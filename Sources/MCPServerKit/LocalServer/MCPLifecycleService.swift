internal import MCP
import ServiceLifecycle

struct MCPLifecycleService: Service {
    let server: Server
    let transport: any Transport

    func run() async throws {
        try await withGracefulShutdownHandler {
            try await server.start(transport: transport)
            try await server.waitUntilFinished()
        } onGracefulShutdown: {
            Task {
                await server.stop()
            }
        }
    }
}
