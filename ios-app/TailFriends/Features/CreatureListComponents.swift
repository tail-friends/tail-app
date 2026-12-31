import SwiftUI

enum CreatureListViewMode {
    case list
    case wheel
}

/// Figma 06-0 계열 화면이 함께 쓰는 틀. 배경, 머리글, 본문 순서로 쌓는다.
struct CreatureListScaffold<Content: View>: View {
    let idPrefix: String
    let mode: CreatureListViewMode
    let onSelectMode: (CreatureListViewMode) -> Void
    let onRegister: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 18) {
                header
                content()
                Spacer(minLength: 0)
            }
            .frame(width: 342)
            .frame(maxWidth: .infinity)
            // Figma에서 머리글은 화면 위에서 62pt 아래에 있다.
            .padding(.top, max(4, 62 - geometry.safeAreaInsets.top))
        }
        .background { FigmaBackground().ignoresSafeArea() }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text("내 아이들")
                    .font(.custom("Jua", size: 13, relativeTo: .title3))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("\(idPrefix).title")

                Text("등록순 · 7마리")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("\(idPrefix).sortCount")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(alignment: .top, spacing: 0) {
                modeButton(title: "목록", value: .list, identifier: "list")
                modeButton(title: "휠", value: .wheel, identifier: "wheel")
            }
            .padding(4)
            .figmaGlass(in: Capsule())
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("\(idPrefix).mode")

            Button(action: onRegister) {
                Image("creature_list_registration_plus")
                    .frame(width: 36, height: 36)
                    .background(Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255), in: Circle())
                    .contentShape(Rectangle().inset(by: -4))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("개체 등록")
            .accessibilityIdentifier("\(idPrefix).registration.plus")
        }
        .frame(minHeight: 36)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).header")
    }

    private func modeButton(title: String, value: CreatureListViewMode, identifier: String) -> some View {
        let isSelected = mode == value

        return Button { onSelectMode(value) } label: {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(isSelected ? CreatureDetailStyle.ink : CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .padding(.horizontal, isSelected ? 11 : 10)
                .padding(.vertical, isSelected ? 6 : 5)
                .background {
                    if isSelected { Color.clear.figmaSelectedSurface(in: Capsule()) }
                }
                .contentShape(Rectangle().inset(by: -9))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title) 보기")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("\(idPrefix).mode.\(identifier)")
    }
}

/// 빈 상태와 오류 화면이 함께 쓰는 가운데 안내.
struct CreatureListStateMessage<Action: View>: View {
    let title: String
    let subtitle: String
    let idPrefix: String
    @ViewBuilder let action: () -> Action

    var body: some View {
        VStack(spacing: 14) {
            Circle()
                .strokeBorder(
                    CreatureDetailStyle.line,
                    style: StrokeStyle(lineWidth: 1, dash: [3, 4])
                )
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)

            VStack(spacing: 4) {
                Text(title)
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 22)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("\(idPrefix).title")

                Text(subtitle)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("\(idPrefix).subtitle")
            }
            .multilineTextAlignment(.center)

            action()
                .frame(width: 200)
        }
        .padding(.top, 110)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }
}
