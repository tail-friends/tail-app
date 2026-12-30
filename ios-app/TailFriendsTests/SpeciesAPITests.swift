import XCTest
@testable import TailFriends

final class SpeciesAPITests: XCTestCase {
    override func tearDown() {
        StubURLProtocol.handler = nil
        super.tearDown()
    }

    func testConfigurationAcceptsOnlyAPlainHTTPSOrigin() {
        XCTAssertNotNil(APIConfiguration(origin: "https://api.example.com"))
        for origin in [nil, "", "http://api.example.com", "https://", "https://api.example.com/api/v1",
                       "https://user:pw@api.example.com", "https://api.example.com?a=1"] {
            XCTAssertNil(APIConfiguration(origin: origin), origin ?? "nil")
        }
    }

    func testAppBundleHasAServerAddress() {
        XCTAssertNotNil(APIConfiguration.fromBundle())
    }

    /// 2026-12-31 실제 응답에서 옮긴 항목. scientificName은 null일 수 있다.
    func testSpeciesListDecodesServerResponse() async throws {
        respond(200, """
        {"success":true,"error":null,"data":{"species":[
          {"id":1,"name":"레오파드 게코","shape":"gecko","spiky":false,"feedIntervalDays":4,"shedIntervalDays":null,
           "envRange":{"hot":{"min":34.0,"max":36.0},"cool":{"min":21.0,"max":25.0},"humidity":{"min":30,"max":40}},
           "defaultHome":"desert","category":"reptile","englishName":"Leopard gecko",
           "scientificName":"Eublepharis macularius","aliases":[]},
          {"id":2,"name":"이름만","shape":"snake","englishName":null,"scientificName":null,"aliases":null}]}}
        """)
        let species = try await repository().species()

        XCTAssertEqual(StubURLProtocol.lastRequest?.url?.absoluteString, "https://api.example.com/api/v1/species")
        XCTAssertNil(StubURLProtocol.lastRequest?.value(forHTTPHeaderField: "Authorization"))
        XCTAssertEqual(species.map(\.id), [1, 2])
        XCTAssertTrue(species[0].matches("leopard"))
        XCTAssertFalse(species[1].matches("leopard"))
    }

    func testFailuresAreReportedByKind() async {
        await assertFailure(.server(status: 401, code: "UNAUTHORIZED")) {
            respond(401, #"{"success":false,"data":null,"error":{"code":"UNAUTHORIZED","message":"로그인이 필요해요"}}"#)
        }
        await assertFailure(.http(status: 502)) { respond(502, "<html></html>") }
        await assertFailure(.invalidResponse) { respond(200, #"{"success":true,"data":null,"error":null}"#) }
        await assertFailure(.invalidResponse) { respond(200, #"{"success":false,"data":{"species":[]},"error":null}"#) }
        await assertFailure(.invalidResponse) {
            respond(200, """
            {"success":true,"error":null,"data":{"species":[
              {"id":1,"name":"가","shape":"gecko"},{"id":1,"name":"나","shape":"gecko"}]}}
            """)
        }
        await assertFailure(.timeout) { StubURLProtocol.handler = { _ in throw URLError(.timedOut) } }
        await assertFailure(.connection) { StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) } }
        await assertFailure(.cancelled) { StubURLProtocol.handler = { _ in throw URLError(.cancelled) } }
    }

    func testMissingAddressFailsInsteadOfUsingSamples() async {
        do {
            _ = try await APISpeciesRepository(client: nil).species()
            XCTFail("Expected an error")
        } catch {
            XCTAssertEqual(error as? APIError, .notConfigured)
        }
    }

    private func assertFailure(_ expected: APIError, line: UInt = #line, when prepare: () -> Void) async {
        prepare()
        do {
            _ = try await repository().species()
            XCTFail("Expected \(expected)", line: line)
        } catch {
            XCTAssertEqual(error as? APIError, expected, line: line)
        }
    }

    private func respond(_ status: Int, _ body: String) {
        StubURLProtocol.handler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (response, Data(body.utf8))
        }
    }

    private func repository() -> APISpeciesRepository {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APISpeciesRepository(client: APIClient(
            configuration: APIConfiguration(origin: "https://api.example.com")!,
            session: URLSession(configuration: configuration)
        ))
    }
}

private final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?
    static var lastRequest: URLRequest?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastRequest = request
        do {
            guard let handler = Self.handler else { throw URLError(.unknown) }
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
