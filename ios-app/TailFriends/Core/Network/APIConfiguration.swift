import Foundation

/// 서버 주소는 빌드 설정 `TAIL_API_BASE_URL`에서만 읽는다.
struct APIConfiguration: Equatable {
    let baseURL: URL

    init?(origin: String?) {
        guard let origin,
              let components = URLComponents(string: origin),
              components.scheme == "https",
              let host = components.host, !host.isEmpty,
              components.user == nil, components.password == nil,
              components.query == nil, components.fragment == nil,
              ["", "/"].contains(components.path),
              let url = components.url else { return nil }
        baseURL = url
    }

    static func fromBundle(_ bundle: Bundle = .main) -> APIConfiguration? {
        APIConfiguration(origin: bundle.object(forInfoDictionaryKey: "TailAPIBaseURL") as? String)
    }
}
