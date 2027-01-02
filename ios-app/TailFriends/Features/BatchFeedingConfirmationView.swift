import SwiftUI

struct BatchFeedingConfirmationView: View {
    let onBack: () -> Void

    @State private var rows = BatchFeedingSample.rows
    @State private var notice: String?

    var body: some View {
        FigmaScreen(title: "3마리 급여 완료", idPrefix: "batchFeeding", onBack: onBack) {
            EmptyView()
        } content: {
            helper("먹이와 개수는 개체별 직전 기록으로 채웠어요", identifier: "batchFeeding.hint")

            VStack(spacing: 0) {
                ForEach(rows.indices, id: \.self) { index in
                    if index > 0 {
                        CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                    }
                    feedingRow(index: index)
                }
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 3)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)

            helper("하나라도 저장에 실패하면 전부 저장하지 않아요", identifier: "batchFeeding.sampleCopy")
        } bottom: {
            VStack(spacing: 12) {
                toast
                FigmaPrimaryButton(title: "3마리 저장", identifier: "batchFeeding.save", height: 50) {
                    notice = "저장 기능은 아직 연결되지 않았어요. 이 화면의 예시 데이터는 저장되지 않아요."
                }
            }
        }
        .alert("저장 미리보기", isPresented: Binding(
            get: { notice != nil },
            set: { if !$0 { notice = nil } }
        )) {
            Button("확인", role: .cancel) { notice = nil }
        } message: {
            Text(notice ?? "")
        }
    }

    private func helper(_ text: String, identifier: String) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.tertiary)
            .frame(minHeight: 14)
            .accessibilityIdentifier(identifier)
    }

    private func feedingRow(index: Int) -> some View {
        let row = rows[index]
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                FigmaPetAvatar(initial: row.avatar)

                Text(row.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("batchFeeding.name.\(index)")

                Spacer()

                HStack(spacing: 6) {
                    Text("안 먹음")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .accessibilityHidden(true)
                    FigmaSwitch(
                        title: "\(row.name) 안 먹음",
                        isOn: $rows[index].didNotEat,
                        identifier: "batchFeeding.didNotEat.\(index)"
                    )
                }
            }

            HStack(spacing: 8) {
                pillSelection(
                    title: row.food, options: ["귀뚜라미", "밀웜"], isEmphasized: !row.didNotEat, id: "food.\(index)"
                ) { rows[index].food = $0 }
                pillSelection(title: "\(row.count)마리", options: ["3마리", "4마리", "5마리"], id: "count.\(index)") { value in
                    rows[index].count = Int(value.replacingOccurrences(of: "마리", with: "")) ?? rows[index].count
                }
            }
            .disabled(row.didNotEat)
            .opacity(row.didNotEat ? 0.4 : 1)
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchFeeding.row.\(index)")
    }

    private func pillSelection(
        title: String, options: [String], isEmphasized: Bool = false, id: String, select: @escaping (String) -> Void
    ) -> some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { select(option) }
            }
        } label: {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(isEmphasized ? CreatureDetailStyle.ink : CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .padding(.horizontal, isEmphasized ? 13 : 15)
                .padding(.vertical, 8)
                .background {
                    if isEmphasized {
                        Color.clear.figmaSelectedSurface(in: Capsule())
                    } else {
                        Color.clear.figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                    }
                }
        }
        .buttonStyle(FigmaButtonStyle())
        .accessibilityIdentifier("batchFeeding.\(id)")
    }

    private var toast: some View {
        HStack(spacing: 10) {
            Text("3마리 급여를 기록했어요")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .tracking(-0.1)
                .frame(minHeight: 19)
            Text("되돌리기 5")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .frame(minHeight: 16)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.white.opacity(0.14), in: Capsule())
        }
        .foregroundStyle(.white)
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background(CreatureDetailStyle.ink, in: Capsule())
        // Figma에서 토스트는 가운데보다 9pt 왼쪽에 있다.
        .offset(x: -9)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("3마리 급여를 기록했어요, 화면 예시이며 실제 기록은 저장되지 않았어요")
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
