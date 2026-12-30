import SwiftUI

struct CharacterGenerationPreview: View {
    let onClose: () -> Void
    let onCancel: () -> Void

    private let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    private let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    private let tertiary = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    private let border = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
    private let green = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                Image("character_generation_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                HStack {
                    Text("9:41")
                    Spacer()
                    Image("character_generation_indicators")
                        .resizable()
                        .frame(width: 68, height: 13)
                }
                .font(.custom("Jua", size: 16, relativeTo: .caption))
                .foregroundStyle(ink)
                .padding(.horizontal, 36)
                .frame(width: geometry.size.width, height: 54)
                .position(x: geometry.size.width / 2, y: 27)

                HStack {
                    Button(action: onClose) {
                        Image("character_generation_close")
                            .resizable()
                            .frame(width: 16, height: 16)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.72), in: Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 1))
                    }
                    .frame(width: 44, height: 44)
                    .accessibilityLabel("닫기")
                    .accessibilityIdentifier("generation.close")
                    Spacer()
                    Color.clear.frame(width: 36, height: 36)
                }
                .frame(width: max(0, geometry.size.width - 48), height: 44)
                .position(x: geometry.size.width / 2, y: 80)

                progressView
                    .frame(width: 220, height: 220)
                    .position(x: geometry.size.width / 2, y: 280)

                VStack(spacing: 4) {
                    Text("사진을 읽는 중…")
                        .font(.custom("Jua", size: 16, relativeTo: .headline))
                        .foregroundStyle(ink)
                    Text("먼저 사진 색으로 미리보기를 만들었어요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(secondary)
                }
                .frame(width: max(0, geometry.size.width - 48), height: 36)
                .position(x: geometry.size.width / 2, y: 442)

                stepsCard
                    .frame(width: max(0, geometry.size.width - 48))
                    .position(x: geometry.size.width / 2, y: 574.5)

                Button(action: onCancel) {
                    Text("취소")
                        .font(.custom("Jua", size: 14, relativeTo: .body))
                        .foregroundStyle(ink)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(.white.opacity(0.62), in: Capsule())
                        .overlay(Capsule().stroke(.white, lineWidth: 1))
                }
                .accessibilityIdentifier("generation.cancel")
                .frame(width: max(0, geometry.size.width - 48), height: 50)
                .position(x: geometry.size.width / 2, y: 785)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .preferredColorScheme(.light)
    }

    private var progressView: some View {
        ZStack {
            Image("character_generation_ring")
                .resizable()
                .frame(width: 220, height: 220)
            Circle()
                .fill(LinearGradient(colors: [green, Color(red: 0.74, green: 0.68, blue: 0.60)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 168, height: 168)
            Text("68%")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .foregroundStyle(ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(.white.opacity(0.86), in: Capsule())
                .offset(y: 100)
                .accessibilityIdentifier("generation.progress")
        }
        .accessibilityElement(children: .contain)
    }

    private var stepsCard: some View {
        VStack(spacing: 0) {
            stepRow("기기에서 주요 색 추출", status: "완료", state: .complete)
            Rectangle().fill(border).frame(height: 1)
            stepRow("AI 분석 (체형·무늬·색 4개)", status: "진행 중", state: .active)
            Rectangle().fill(border).frame(height: 1)
            stepRow("캐릭터 생성", status: "대기", state: .pending)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
        .background(.white.opacity(0.52), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white, lineWidth: 1))
        .shadow(color: ink.opacity(0.08), radius: 16, y: 8)
    }

    private enum StepState { case complete, active, pending }

    private func stepRow(_ title: String, status: String, state: StepState) -> some View {
        HStack(spacing: 10) {
            Group {
                if state == .complete {
                    Image("character_generation_check_on")
                        .resizable()
                } else {
                    Image("character_generation_check_off")
                        .resizable()
                }
            }
            .frame(width: 18, height: 18)
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(state == .pending ? tertiary : ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(status)
                .font(.custom("Jua", size: state == .active ? 13 : 11, relativeTo: .caption))
                .foregroundStyle(state == .pending ? tertiary : ink)
        }
        .padding(.vertical, 12)
    }
}
