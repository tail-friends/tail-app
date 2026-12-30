import SwiftUI

struct BatchFeedingConfirmationView: View {
    let onBack: () -> Void

    @State private var rows = BatchFeedingSample.rows
    @State private var notice: String?

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                BatchFeedingPalette.canvas.ignoresSafeArea()
                Image("batch_feeding_confirmation_background")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 24)

                    Text("먹이와 개수는 개체별 직전 기록으로 채웠어요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(BatchFeedingPalette.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.top, 23)
                        .accessibilityIdentifier("batchFeeding.hint")

                    VStack(spacing: 0) {
                        ForEach(rows.indices, id: \.self) { index in
                            feedingRow(index: index)
                            if index < rows.count - 1 {
                                Rectangle()
                                    .fill(BatchFeedingPalette.line.opacity(0.65))
                                    .frame(height: 1)
                                    .padding(.leading, 20)
                                    .accessibilityHidden(true)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.ultraThinMaterial)
                            .overlay {
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(LinearGradient(
                                        colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ))
                            }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 22)
                            .strokeBorder(.white.opacity(0.92), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 21)

                    Text("안내 시안 · 하나라도 저장에 실패하면 전부 저장하지 않아요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption2))
                        .foregroundStyle(BatchFeedingPalette.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.top, 19)
                        .accessibilityIdentifier("batchFeeding.sampleCopy")

                    Spacer(minLength: 12)
                }
                .padding(.top, 46)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .overlay(alignment: .bottom) {
                VStack(spacing: 12) {
                    staticToast
                    saveButton
                }
                .padding(.horizontal, 24)
                .padding(.bottom, geometry.safeAreaInsets.bottom)
                .offset(y: 26)
            }
        }
        .preferredColorScheme(.light)
        .alert("저장 미리보기", isPresented: Binding(
            get: { notice != nil },
            set: { if !$0 { notice = nil } }
        )) {
            Button("확인", role: .cancel) { notice = nil }
        } message: {
            Text(notice ?? "")
        }
    }

    private var saveButton: some View {
        Button {
            notice = "저장 기능은 아직 연결되지 않았어요. 이 화면의 예시 데이터는 저장되지 않아요."
        } label: {
            Text("3마리 저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(BatchFeedingPalette.green, in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("batchFeeding.save")
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: onBack) {
            Image("batch_feeding_confirmation_back")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(BatchFeedingPalette.ink)
                    .frame(width: 36, height: 36)
                    .background(LinearGradient(colors: [.white.opacity(0.94), .white.opacity(0.64)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("batchFeeding.back")

            Spacer()

            Text("3마리 급여 완료")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(BatchFeedingPalette.ink)
                .accessibilityIdentifier("batchFeeding.title")

            Spacer()
            Color.clear.frame(width: 36, height: 36)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private func feedingRow(index: Int) -> some View {
        let row = rows[index]
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(row.avatar)
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(BatchFeedingPalette.green, in: Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                    .accessibilityHidden(true)

                Text(row.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(BatchFeedingPalette.ink)
                    .accessibilityIdentifier("batchFeeding.name.\(index)")

                Spacer()

                HStack(spacing: 6) {
                    Text("안 먹음")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(BatchFeedingPalette.secondary)
                    Button {
                        rows[index].didNotEat.toggle()
                    } label: {
                        Image(rows[index].didNotEat ? "batch_feeding_confirmation_switch_on" : "batch_feeding_confirmation_switch_off")
                            .resizable()
                            .frame(width: 40, height: 24)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(row.name) 안 먹음")
                    .accessibilityValue(rows[index].didNotEat ? "켜짐" : "꺼짐")
                    .accessibilityIdentifier("batchFeeding.didNotEat.\(index)")
                }
            }

            HStack(spacing: 8) {
                pillSelection(title: rows[index].food, options: ["귀뚜라미", "밀웜"], id: "food.\(index)") { value in
                    rows[index].food = value
                }
                pillSelection(title: "\(rows[index].count)마리", options: ["3마리", "4마리", "5마리"], id: "count.\(index)") { value in
                    rows[index].count = Int(value.replacingOccurrences(of: "마리", with: "")) ?? rows[index].count
                }
            }
            .disabled(rows[index].didNotEat)
            .opacity(rows[index].didNotEat ? 0.4 : 1)
        }
        .padding(.vertical, 15)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchFeeding.row.\(index)")
    }

    private func pillSelection(title: String, options: [String], id: String, select: @escaping (String) -> Void) -> some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { select(option) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(title)
            }
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(BatchFeedingPalette.ink)
            .padding(.horizontal, id.hasPrefix("count") ? 14 : 12)
            .padding(.vertical, 7)
            .background(id.hasPrefix("food") ? Color.white : Color.white.opacity(0.64), in: Capsule())
            .overlay(Capsule().strokeBorder(id.hasPrefix("food") ? BatchFeedingPalette.line.opacity(0.9) : .white, lineWidth: 1))
        }
        .accessibilityIdentifier("batchFeeding.\(id)")
    }

    private var staticToast: some View {
        HStack(spacing: 10) {
            Text("미리보기 · 급여 기록")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text("되돌리기 5")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.white.opacity(0.14), in: Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background(Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0), in: Capsule())
        .frame(width: 244, height: 44)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("batchFeeding.staticToastPreview")
    }

}

private struct BatchFeedingSample {
    var name: String
    var avatar: String
    var food: String
    var count: Int
    var didNotEat: Bool

    static let rows = [
        BatchFeedingSample(name: "레오", avatar: "레", food: "귀뚜라미", count: 4, didNotEat: false),
        BatchFeedingSample(name: "욱이", avatar: "욱", food: "귀뚜라미", count: 5, didNotEat: false),
        BatchFeedingSample(name: "하루", avatar: "하", food: "밀웜", count: 3, didNotEat: true)
    ]
}

private enum BatchFeedingPalette {
    static let canvas = Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255)
    static let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    static let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    static let muted = Color(red: 124 / 255, green: 117 / 255, blue: 105 / 255)
    static let line = Color(red: 220 / 255, green: 215 / 255, blue: 204 / 255)
    static let green = Color(red: 0.28, green: 0.53, blue: 0.40)
}
