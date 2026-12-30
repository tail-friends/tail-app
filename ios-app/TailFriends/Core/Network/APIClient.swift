import Foundation

enum APIError: Error, Equatable {
    case notConfigured
    case cancelled
    case timeout
    case connection
    case http(status: Int)
    /// 서버가 정한 오류 코드. 서버 문구는 로그에 남기지 않는다.
    case server(status: Int, code: String)
    case invalidResponse
}

struct APIClient {
    let configuration: APIConfiguration
    let session: URLSession

    init(configuration: APIConfiguration, session: URLSession = APIClient.makeSession()) {
        self.configuration = configuration
        self.session = session
    }

    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 40
        return URLSession(configuration: configuration)
    }

    func get<Value: Decodable>(_ path: String, as type: Value.Type = Value.self) async throws -> Value {
        var request = URLRequest(url: configuration.baseURL.appending(path: path))
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request, delegate: RedirectBlocker())
        } catch let error as URLError {
            throw Self.map(error)
        } catch is CancellationError {
            throw APIError.cancelled
        }

        guard let status = (response as? HTTPURLResponse)?.statusCode else { throw APIError.invalidResponse }
        guard (200..<300).contains(status) else {
            if let code = try? JSONDecoder().decode(FailureEnvelope.self, from: data).error.code {
                throw APIError.server(status: status, code: code)
            }
            throw APIError.http(status: status)
        }
        guard let envelope = try? JSONDecoder().decode(SuccessEnvelope<Value>.self, from: data),
              envelope.success else { throw APIError.invalidResponse }
        return envelope.data
    }

    private static func map(_ error: URLError) -> APIError {
        switch error.code {
        case .cancelled: .cancelled
        case .timedOut: .timeout
        default: .connection
        }
    }
}

private struct SuccessEnvelope<Value: Decodable>: Decodable {
    let success: Bool
    let data: Value
}

private struct FailureEnvelope: Decodable {
    struct Failure: Decodable { let code: String }
    let error: Failure
}

/// 승인된 주소 밖으로 요청이 넘어가지 않게 한다.
private final class RedirectBlocker: NSObject, URLSessionTaskDelegate {
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest
    ) async -> URLRequest? {
        nil
    }
}
