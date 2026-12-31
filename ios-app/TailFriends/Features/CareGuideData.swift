import Foundation

struct CareGuideSection: Identifiable {
    let title: String
    let detail: String

    var id: String { title }
}

enum CareGuideExamples {
    static let sections = [
        CareGuideSection(
            title: "습성",
            detail: "야행성이며 온순해요. 꼬리에 영양을 저장해서 꼬리가 통통하면 건강한 편이에요."
        ),
        CareGuideSection(
            title: "먹이",
            detail: "성체는 4일마다 귀뚜라미·밀웜 4~6마리. 칼슘 더스팅을 함께 해 주세요."
        ),
        CareGuideSection(
            title: "환경",
            detail: "핫존 30–32°C, 쿨존 24–27°C, 습도 30–40%. 탈피 때는 습식 은신처를 넣어 주세요."
        ),
        CareGuideSection(
            title: "건강",
            detail: "거식이 길어지거나 꼬리가 가늘어지면 특수동물 병원 진료를 권해요."
        )
    ]
}
