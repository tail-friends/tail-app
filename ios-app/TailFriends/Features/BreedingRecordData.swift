import SwiftUI

struct BreedingParticipant: Identifiable {
    let id: String
    let role: String
    let name: String
}

struct BreedingRecordRow: Identifiable {
    let id: String
    let title: String
    let value: String
}

enum BreedingRecordExamples {
    static let participants = [
        BreedingParticipant(id: "female", role: "암컷", name: "욱이 (내 개체)"),
        BreedingParticipant(id: "male", role: "수컷", name: "썬 (외부 개체)")
    ]

    static let rows = [
        BreedingRecordRow(id: "matingDate", title: "메이팅일", value: "2026.08.10"),
        BreedingRecordRow(id: "layingDate", title: "산란일 · 알", value: "2026.09.04 · 2개"),
        BreedingRecordRow(id: "incubationTemperature", title: "인큐베이션 온도", value: "29.5°C"),
        BreedingRecordRow(id: "expectedHatchDate", title: "예상 해칭일", value: "2026.10.30")
    ]

    static let hatchCountdown = "해칭까지 D-10"
    static let hatchHelper = "해칭하면 새끼를 개체로 바로 등록해요"
    static let registrationNotice = "아기 개체 등록은 아직 연결되지 않았어요."
}

enum BreedingRecordPalette {
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let tertiary = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let border = Color(red: 230 / 255.0, green: 225 / 255.0, blue: 214 / 255.0)
    static let forest = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let successBackground = Color(red: 228 / 255.0, green: 238 / 255.0, blue: 223 / 255.0)
    static let shadow = Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0).opacity(0.08)
}
