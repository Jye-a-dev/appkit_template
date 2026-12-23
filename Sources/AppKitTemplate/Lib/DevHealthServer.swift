import Foundation
import Network

final class DevHealthServer: @unchecked Sendable {
    private let port: UInt16
    private let environment: AppEnvironment
    private let queue = DispatchQueue(label: "com.example.appkittemplate.devhealth")
    private var listener: NWListener?

    init(port: UInt16, environment: AppEnvironment) {
        self.port = port
        self.environment = environment
    }

    func start() throws {
        guard environment == .development else {
            return
        }
        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            throw AppEnvError.invalidPort(String(port))
        }

        let listener = try NWListener(using: .tcp, on: nwPort)
        listener.newConnectionHandler = { [weak self] connection in
            self?.handle(connection: connection)
        }
        listener.start(queue: queue)
        self.listener = listener
    }

    func stop() {
        listener?.cancel()
        listener = nil
    }

    private func handle(connection: NWConnection) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] data, _, _, error in
            guard let self, error == nil, let data,
                  let request = String(data: data, encoding: .utf8)
            else {
                connection.cancel()
                return
            }

            let responseData = buildResponse(for: request)
            connection.send(content: responseData, completion: .contentProcessed { _ in
                connection.cancel()
            })
        }
    }

    private func buildResponse(for request: String) -> Data {
        let firstLine = request.components(separatedBy: "\r\n").first ?? ""
        let isHealthCheck = firstLine.hasPrefix("GET /health ")

        if isHealthCheck {
            let body = "{\"status\":\"ok\",\"env\":\"\(environment.rawValue)\",\"port\":\(port)}"
            let header = [
                "HTTP/1.1 200 OK",
                "Content-Type: application/json; charset=utf-8",
                "Content-Length: \(body.utf8.count)",
                "Connection: close",
                "",
                body
            ].joined(separator: "\r\n")
            return Data(header.utf8)
        }

        let notFoundBody = "{\"error\":\"Not Found\"}"
        let header = [
            "HTTP/1.1 404 Not Found",
            "Content-Type: application/json; charset=utf-8",
            "Content-Length: \(notFoundBody.utf8.count)",
            "Connection: close",
            "",
            notFoundBody
        ].joined(separator: "\r\n")
        return Data(header.utf8)
    }
}
