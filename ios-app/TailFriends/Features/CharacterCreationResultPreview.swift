import SwiftUI

struct CharacterCreationResultPreview: View {
    let onClose: () -> Void
    let onSave: () -> Void
    let onOtherPhoto: () -> Void

    @State private var selectedShape = "게코"
    @State private var selectedPattern = "점박이"
    @State private var selectedColor = "몸"

    private let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    private let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    private let tertiary = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    private let border = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("character_result_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                statusBar
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                VStack(spacing: 20) {
                    navigationBar
                    previewCard
                    Text("바꾸는 즉시 사육장 캐릭터에 반영돼요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(tertiary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    customizationCard
                    Spacer(minLength: 0)
                    actionButtons
                }
                .padding(.horizontal, 24)
                .padding(.top, 58)
                .padding(.bottom, 28)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .preferredColorScheme(.light)
    }

    private var navigationBar: some View {
        HStack {
            Button(action: onClose) {
                Image("character_result_close")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.72), in: Circle())
                    .overlay(Circle().stroke(.white, lineWidth: 1))
            }
            .frame(width: 44, height: 44)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("characterResult.close")
            Spacer()
            Text("캐릭터 만들기")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(ink)
            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .frame(height: 44)
    }

    private var statusBar: some View {
        HStack {
            Text("9:41")
                .font(.custom("Jua", size: 16, relativeTo: .body))
                .foregroundStyle(ink)
            Spacer()
            Image("character_result_indicators")
                .resizable()
                .frame(width: 68, height: 13)
        }
        .padding(.leading, 36)
        .padding(.trailing, 28)
        .padding(.top, 19)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("오전 9시 41분, 상태 표시")
    }

    private var previewCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24)
                .fill(.white.opacity(0.48))
            Text("AI가 본 모습: 탠저린 레오파드 게코")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(.white.opacity(0.78), in: Capsule())
                .overlay(Capsule().stroke(.white, lineWidth: 1))
                .padding(13)
        }
        .frame(height: 210)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white, lineWidth: 1))
        .shadow(color: ink.opacity(0.08), radius: 16, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("AI가 본 모습: 탠저린 레오파드 게코")
        .accessibilityIdentifier("characterResult.previewCard")
    }

    private var customizationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            selectorSection("체형", options: ["게코", "도마뱀", "뱀", "거북"], selected: $selectedShape)
            selectorSection("무늬", options: ["점박이", "가로 밴드", "세로 줄", "없음"], selected: $selectedPattern)
            VStack(alignment: .leading, spacing: 8) {
                Text("색")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(secondary)
                HStack(spacing: 8) {
                    colorOption("몸", asset: "character_result_color_body")
                    colorOption("무늬", asset: "character_result_color_pattern")
                    colorOption("배", asset: "character_result_color_belly")
                    colorOption("눈", asset: "character_result_color_pattern")
                }
            }
        }
        .padding(18)
        .background(.white.opacity(0.48), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white, lineWidth: 1))
        .shadow(color: ink.opacity(0.08), radius: 16, y: 8)
    }

    private func selectorSection(_ title: String, options: [String], selected: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(secondary)
            HStack(spacing: 0) {
                ForEach(options, id: \.self) { option in
                    Button {
                        selected.wrappedValue = option
                    } label: {
                        Text(option)
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                            .foregroundStyle(selected.wrappedValue == option ? ink : tertiary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 36)
                            .background {
                                if selected.wrappedValue == option {
                                    Capsule().fill(.white).shadow(color: ink.opacity(0.08), radius: 3, y: 1)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("characterResult.\(title).\(option)")
                    .accessibilityAddTraits(selected.wrappedValue == option ? .isSelected : [])
                }
            }
            .padding(3)
            .background(.white.opacity(0.42), in: Capsule())
            .overlay(Capsule().stroke(.white, lineWidth: 1))
        }
    }

    private func colorOption(_ title: String, asset: String) -> some View {
        Button {
            selectedColor = title
        } label: {
            VStack(spacing: 6) {
                Image(asset).resizable().frame(width: 26, height: 26)
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(ink)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(selectedColor == title ? border : .clear, lineWidth: 1))
            .shadow(color: ink.opacity(0.06), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("characterResult.color.\(title)")
        .accessibilityAddTraits(selectedColor == title ? .isSelected : [])
    }

    private var actionButtons: some View {
        VStack(spacing: 8) {
            Button(action: onSave) {
                Text("저장")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255), in: Capsule())
            }
            .accessibilityIdentifier("characterResult.save")
            Button(action: onOtherPhoto) {
                Text("다른 사진 고르기")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(.white.opacity(0.62), in: Capsule())
                    .overlay(Capsule().stroke(.white, lineWidth: 1))
            }
            .accessibilityIdentifier("characterResult.otherPhoto")
        }
    }
}
