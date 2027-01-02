import SwiftUI

struct CharacterGenerationPreview: View {
    let onClose: () -> Void
    let onCancel: () -> Void

    var body: some View {
        // Figma에서 머리글(102) 아래 요소는 170, 424, 500에 놓인다.
        FigmaScreen(title: "", idPrefix: "generation", spacing: 0, isClose: true, onBack: onClose) {
            EmptyView()
        } content: {
            progressView
                .frame(maxWidth: .infinity)
                .padding(.top, 68)

            VStack(spacing: 4) {
                Text("사진을 읽는 중…")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 22)
                Text("먼저 사진 색으로 미리보기를 만들었어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 34)
            .padding(.bottom, 36)

            stepsCard
        } bottom: {
            FigmaGlassButton(title: "취소", identifier: "generation.cancel", isSubtle: true, action: onCancel)
        }
    }

    private var progressView: some View {
        ZStack {
            Image("character_generation_ring")
                .resizable()
                .frame(width: 220, height: 220)
            FigmaDiagonalGradient(stops: [
                .init(color: CreatureDetailStyle.green, location: 0.25),
                .init(color: Color(red: 189 / 255, green: 173 / 255, blue: 153 / 255), location: 0.75)
            ])
            .frame(width: 168, height: 168)
            .clipShape(Circle())
        }
        .overlay(alignment: .top) {
            Text("68%")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
                .padding(.horizontal, 13)
                .padding(.vertical, 5)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                .offset(y: 196)
                .accessibilityIdentifier("generation.progress")
        }
        .accessibilityElement(children: .contain)
    }

    private var stepsCard: some View {
        VStack(spacing: 0) {
            stepRow("기기에서 주요 색 추출", status: "완료", state: .complete)
            CreatureDetailStyle.line.frame(height: 1)
            stepRow("AI 분석 (체형·무늬·색 4개)", status: "진행 중", state: .active)
            CreatureDetailStyle.line.frame(height: 1)
            stepRow("캐릭터 생성", status: "대기", state: .pending)
        }
        .padding(.horizontal, 19)
        .padding(.vertical, 7)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private enum StepState { case complete, active, pending }

    private func stepRow(_ title: String, status: String, state: StepState) -> some View {
        HStack(spacing: 10) {
            Image(state == .complete ? "character_generation_check_on" : "character_generation_check_off")
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(state == .pending ? CreatureDetailStyle.tertiary : CreatureDetailStyle.ink)
                .frame(maxWidth: .infinity, minHeight: 19, alignment: .leading)
            Text(status)
                .font(.custom("Jua", size: state == .active ? 13 : 11, relativeTo: .caption))
                .foregroundStyle(state == .active ? CreatureDetailStyle.ink : CreatureDetailStyle.tertiary)
        }
        .padding(.vertical, 12)
    }
}
