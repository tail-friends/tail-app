import SwiftUI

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

enum CareGuidePalette {
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let tertiary = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let forest = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let shadow = Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0).opacity(0.08)
}
