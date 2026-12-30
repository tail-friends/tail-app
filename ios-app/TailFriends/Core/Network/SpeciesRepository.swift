import SwiftUI

struct Species: Decodable, Equatable, Identifiable {
    let id: Int
    let name: String
    let shape: String
    let englishName: String?
    let scientificName: String?
    let aliases: [String]?

    func matches(_ query: String) -> Bool {
        ([name, englishName, scientificName].compactMap { $0 } + (aliases ?? []))
            .contains { $0.localizedCaseInsensitiveContains(query) }
    }
}

/// 직접 입력한 종은 서버 ID가 없다.
struct SpeciesSelection: Equatable {
    let id: Int?
    let name: String
}

protocol SpeciesRepository {
    func species() async throws -> [Species]
}

struct APISpeciesRepository: SpeciesRepository {
    /// 서버 주소가 없으면 nil이며, 예시 목록으로 대신하지 않고 오류로 처리한다.
    let client: APIClient?

    func species() async throws -> [Species] {
        guard let client else { throw APIError.notConfigured }
        let items = try await client.get("api/v1/species", as: SpeciesList.self).species
        guard Set(items.map(\.id)).count == items.count,
              items.allSatisfy({ $0.id > 0 && !$0.name.isEmpty }) else { throw APIError.invalidResponse }
        return items
    }

    private struct SpeciesList: Decodable { let species: [Species] }
}

extension APISpeciesRepository {
    static let live = APISpeciesRepository(client: APIConfiguration.fromBundle().map { APIClient(configuration: $0) })
}

private struct SpeciesRepositoryKey: EnvironmentKey {
    static let defaultValue: (any SpeciesRepository)? = nil
}

extension EnvironmentValues {
    /// nil이면 미리보기용 예시 목록을 보여 준다. 일반 실행에서는 앱 진입점이 서버 저장소를 넣는다.
    var speciesRepository: (any SpeciesRepository)? {
        get { self[SpeciesRepositoryKey.self] }
        set { self[SpeciesRepositoryKey.self] = newValue }
    }
}

#if DEBUG
/// UI 테스트용. 첫 요청은 실패하고 다시 시도하면 성공한다.
actor FailingOnceSpeciesRepository: SpeciesRepository {
    private var hasFailed = false

    func species() async throws -> [Species] {
        guard hasFailed else {
            hasFailed = true
            throw APIError.connection
        }
        return [
            Species(id: 1, name: "테스트 게코", shape: "gecko", englishName: "Test gecko", scientificName: nil, aliases: []),
            Species(id: 2, name: "테스트 도마뱀", shape: "lizard", englishName: nil, scientificName: nil, aliases: nil),
            Species(id: 4, name: "테스트 도마뱀 3", shape: "lizard", englishName: nil, scientificName: nil, aliases: nil),
            Species(id: 5, name: "테스트 도마뱀 4", shape: "lizard", englishName: nil, scientificName: nil, aliases: nil),
            Species(id: 6, name: "테스트 도마뱀 5", shape: "lizard", englishName: nil, scientificName: nil, aliases: nil),
            Species(id: 3, name: "테스트 뱀", shape: "snake", englishName: "Test python", scientificName: nil, aliases: ["별칭뱀"])
        ]
    }
}
#endif
