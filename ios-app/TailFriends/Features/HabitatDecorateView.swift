import SwiftUI

struct HabitatDecorateView: View {
    @State private var selectedEnvironment = "사막 · 평소"
    @State private var selectedCategory = "은신처"

    /// 12-4가 같은 화면을 뒤에 깔 때 식별자를 구분한다.
    var idPrefix = "habitatDecorate"
    let onBack: () -> Void
    let onCorkSelection: () -> Void
    /// 없으면 아래 고정 버튼을 표시하지 않는다.
    let onSetDefault: (() -> Void)?

    private let categories = ["유목", "식물", "은신처", "배경"]
    private let columns = [
        GridItem(.flexible(), spacing: 8, alignment: .top),
        GridItem(.flexible(), spacing: 8, alignment: .top)
    ]

    var body: some View {
        ZStack(alignment: .top) {
            FigmaBackground(warmY: 525)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    habitatCanvas
                    environmentPills
                    categoryPicker
                    LazyVGrid(columns: columns, alignment: .center, spacing: 8) {
                        decorationCard("모래 동굴", detail: "보유", asset: "habitat_purchase_cave", owned: true)
                        Button(action: onCorkSelection) {
                            decorationCardContent("코르크 은신처", detail: "300P", asset: "habitat_purchase_cork", owned: false)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("코르크 은신처, 300P")
                        .accessibilityIdentifier("\(idPrefix).item.cork")
                        decorationCard("돌 은신처", detail: "450P", asset: "habitat_purchase_stone", owned: false)
                        decorationCard("반쪽 통나무", detail: "2,000P", asset: "habitat_purchase_log", owned: false)
                            .opacity(0.55)
                    }
                    Text("포인트가 모자라면 구매할 수 없어요 · 같은 날 같은 기록은 1번만 적립")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(HabitatDecoratePalette.tertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                        .frame(minHeight: 14)
                        .accessibilityIdentifier("\(idPrefix).pointNote")
                }
                .padding(.top, 58)
                .padding(.horizontal, 24)
                .frame(maxWidth: 390)
                .frame(maxWidth: .infinity, alignment: .top)
                .padding(.bottom, 112)
            }
            .accessibilityIdentifier("\(idPrefix).scroll")

            if let onSetDefault {
                VStack {
                    Spacer()
                    Button(action: onSetDefault) {
                        Text("평소 사육장으로 정하기")
                            .font(.custom("Jua", size: 14, relativeTo: .body))
                            .tracking(-0.2)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(HabitatDecoratePalette.green, in: Capsule())
                            .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 10, x: 0, y: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("\(idPrefix).setDefault")
                    .padding(.horizontal, 24)
                    .frame(maxWidth: 390)
                    .padding(.bottom, 34)
                }
            }
        }
        .ignoresSafeArea(edges: [.top, .bottom])
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            FigmaBackButton(identifier: "\(idPrefix).back", action: onBack)

            Spacer()
            Text("사육장 꾸미기")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .tracking(-0.2)
                .foregroundStyle(HabitatDecoratePalette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("\(idPrefix).title")
            Spacer()

            Color.clear.frame(width: 36, height: 36)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private var habitatCanvas: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(Color(red: 228.0 / 255.0, green: 221.0 / 255.0, blue: 211.0 / 255.0))
            Image("habitat_purchase_photo_icon")
                .resizable()
                .frame(width: 28, height: 24)
                .position(x: 171, y: 115)
            Image("habitat_purchase_rock")
                .resizable().frame(width: 70, height: 34)
                .position(x: 265, y: 185)
            Image("habitat_purchase_plant")
                .resizable().frame(width: 40, height: 60)
                .position(x: 54, y: 170)
            Image("habitat_purchase_cave")
                .resizable().frame(width: 80, height: 44)
                .overlay {
                    Rectangle().strokeBorder(HabitatDecoratePalette.border.opacity(0.9), lineWidth: 1)
                }
                .position(x: 160, y: 198)
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(HabitatDecoratePalette.ink, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(width: 90, height: 54)
                .position(x: 160, y: 197)

            HStack(alignment: .top) {
                glassPill("1,240P", fontSize: 13, lineHeight: 19, color: HabitatDecoratePalette.ink)
                    .accessibilityIdentifier("\(idPrefix).points")
                Spacer()
                glassPill("장식 3/20", fontSize: 11, lineHeight: 14, color: HabitatDecoratePalette.count)
                    .accessibilityIdentifier("\(idPrefix).decorationCount")
            }
            .padding(.top, 14)
            .padding(.leading, 14)
            .padding(.trailing, 10)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.9), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).canvas")
    }

    private func glassPill(_ text: String, fontSize: CGFloat, lineHeight: CGFloat, color: Color) -> some View {
        Text(text)
            .font(.custom("Jua", size: fontSize))
            .foregroundStyle(color)
            .frame(minHeight: lineHeight)
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
    }

    private var environmentPills: some View {
        HStack(spacing: 8) {
            environmentPill("사막 · 평소")
            environmentPill("열대우림")
            environmentPill("바위 협곡")
            environmentPill("달밤")
            environmentPill("물가")
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .clipped()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).environments")
    }

    private func environmentPill(_ text: String) -> some View {
        Button {
            selectedEnvironment = text
        } label: {
            Text(text)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(selectedEnvironment == text ? HabitatDecoratePalette.ink : HabitatDecoratePalette.secondary)
                .frame(minHeight: 16)
                .padding(.horizontal, selectedEnvironment == text ? 13 : 15)
                .padding(.vertical, 8)
                .modifier(HabitatDecorateChoiceSurface(isSelected: selectedEnvironment == text, isGlass: true))
                .fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityAddTraits(selectedEnvironment == text ? .isSelected : [])
        .accessibilityIdentifier("\(idPrefix).environment.\(text)")
    }

    private var categoryPicker: some View {
        HStack(spacing: 0) {
            ForEach(categories, id: \.self) { category in
                Button {
                    selectedCategory = category
                } label: {
                    Text(category)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(category == selectedCategory ? HabitatDecoratePalette.ink : HabitatDecoratePalette.tertiary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .modifier(HabitatDecorateChoiceSurface(isSelected: category == selectedCategory, isGlass: false))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category)
                .accessibilityAddTraits(category == selectedCategory ? .isSelected : [])
                .accessibilityIdentifier("\(idPrefix).category.\(category)")
            }
        }
        .padding(4)
        .figmaGlass(in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).categories")
    }

    private func decorationCard(_ title: String, detail: String, asset: String, owned: Bool) -> some View {
        decorationCardContent(title, detail: detail, asset: asset, owned: owned)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(idPrefix).item.\(asset)")
    }

    private func decorationCardContent(_ title: String, detail: String, asset: String, owned: Bool) -> some View {
        VStack(spacing: 6) {
            Image(asset)
                .resizable()
                .frame(width: 80, height: 44)
            Text(title)
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .tracking(-0.3)
                .foregroundStyle(HabitatDecoratePalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.86)
                .frame(minHeight: 22)
            Text(detail)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(HabitatDecoratePalette.secondary)
                .frame(minHeight: 14)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, owned ? 11 : 13)
        .modifier(HabitatDecorateCardSurface(isOwned: owned))
        .contentShape(RoundedRectangle(cornerRadius: 22))
    }
}

private struct HabitatDecorateChoiceSurface: ViewModifier {
    let isSelected: Bool
    let isGlass: Bool

    func body(content: Content) -> some View {
        if isSelected {
            content.figmaSelectedSurface(in: Capsule())
        } else if isGlass {
            content.figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
        } else {
            content
        }
    }
}

private struct HabitatDecorateCardSurface: ViewModifier {
    let isOwned: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22)
        if isOwned {
            content.figmaSelectedSurface(in: shape, shadowY: 4, shadowBlur: 14, shadowOpacity: 0.12)
        } else {
            content.figmaGlass(in: shape)
        }
    }
}

#if DEBUG
struct HabitatDecoratePreviewHost: View {
    private enum Screen { case decorate, purchase, detail }
    @State private var screen: Screen = .decorate
    @State private var isShowingDisclosure = false

    var body: some View {
        Group {
            if isShowingDisclosure {
                VStack(spacing: 12) {
                    Text("12 · 사육장 꾸미기")
                        .font(.custom("Jua", size: 18))
                    Text("화면은 샘플 상태예요. 포인트, 구매, 기본 사육장 설정은 저장되지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Button("다시 열기") { isShowingDisclosure = false }
                        .font(.custom("Jua", size: 16))
                        .accessibilityIdentifier("habitatDecorate.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250.0 / 255.0, green: 247.0 / 255.0, blue: 240.0 / 255.0))
            } else {
                switch screen {
                case .decorate:
                    HabitatDecorateView(
                        onBack: { isShowingDisclosure = true },
                        onCorkSelection: { screen = .purchase },
                        onSetDefault: { screen = .detail }
                    )
                case .purchase:
                    HabitatItemPurchasePreviewView(
                        onBack: { screen = .decorate },
                        onSetDefault: { screen = .detail }
                    )
                case .detail:
                    CreatureDetailRecordEmptyView(onBack: { screen = .decorate })
                }
            }
        }
        .preferredColorScheme(.light)
    }
}
#endif

private enum HabitatDecoratePalette {
    static let ink = Color(red: 43.0 / 255.0, green: 42.0 / 255.0, blue: 38.0 / 255.0)
    static let secondary = Color(red: 107.0 / 255.0, green: 103.0 / 255.0, blue: 94.0 / 255.0)
    static let tertiary = Color(red: 115.0 / 255.0, green: 110.0 / 255.0, blue: 101.0 / 255.0)
    static let border = Color(red: 230.0 / 255.0, green: 225.0 / 255.0, blue: 214.0 / 255.0)
    static let count = Color(red: 85.0 / 255.0, green: 81.0 / 255.0, blue: 73.0 / 255.0)
    static let green = Color(red: 47.0 / 255.0, green: 107.0 / 255.0, blue: 87.0 / 255.0)
}
