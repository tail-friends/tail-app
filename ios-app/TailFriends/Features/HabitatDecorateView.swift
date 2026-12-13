import SwiftUI

struct HabitatDecorateView: View {
    @State private var selectedEnvironment = "사막 · 평소"
    @State private var selectedCategory = "은신처"

    let onBack: () -> Void
    let onCorkSelection: () -> Void
    let onSetDefault: () -> Void

    private let categories = ["유목", "식물", "은신처", "배경"]
    private let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 250.0 / 255.0, green: 247.0 / 255.0, blue: 240.0 / 255.0)
                .ignoresSafeArea()

            Image("habitat_purchase_background")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .blur(radius: 18)
                .opacity(0.24)
                .clipped()
                .ignoresSafeArea()
                .accessibilityHidden(true)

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
                        .accessibilityIdentifier("habitatDecorate.item.cork")
                        decorationCard("돌 은신처", detail: "450P", asset: "habitat_purchase_stone", owned: false)
                        decorationCard("반쪽 통나무", detail: "2,000P", asset: "habitat_purchase_log", owned: false)
                    }
                    Text("포인트가 모자라면 구매할 수 없어요 · 같은 날 같은 기록은 1번만 적립")
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(HabitatDecoratePalette.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                        .accessibilityIdentifier("habitatDecorate.pointNote")
                }
                .padding(.top, 58)
                .padding(.horizontal, 24)
                .frame(maxWidth: 390)
                .frame(maxWidth: .infinity, alignment: .top)
                .padding(.bottom, 112)
            }
            .accessibilityIdentifier("habitatDecorate.scroll")

            VStack {
                Spacer()
                Button(action: onSetDefault) {
                    Text("평소 사육장으로 정하기")
                        .font(.custom("Jua", size: 14, relativeTo: .body))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(HabitatDecoratePalette.green, in: Capsule())
                        .shadow(color: HabitatDecoratePalette.ink.opacity(0.15), radius: 12, x: 0, y: 5)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("habitatDecorate.setDefault")
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
        .ignoresSafeArea(edges: [.top, .bottom])
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("health_care_temperature_humidity_back")
                    .resizable()
                    .frame(width: 8, height: 12)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.78), in: Circle())
                    .overlay(Circle().stroke(.white, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로")
            .accessibilityIdentifier("habitatDecorate.back")

            Spacer()
            Text("사육장 꾸미기")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .foregroundStyle(HabitatDecoratePalette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("habitatDecorate.title")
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
                .position(x: 264, y: 184)
            Image("habitat_purchase_plant")
                .resizable().frame(width: 40, height: 60)
                .position(x: 53, y: 169)
            Image("habitat_purchase_cave")
                .resizable().frame(width: 80, height: 44)
                .position(x: 159, y: 197)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(HabitatDecoratePalette.ink, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        .frame(width: 90, height: 54)
                        .position(x: 159, y: 196)
                }

            glassPill("장식 3/20", fontSize: 11)
                .position(x: 296, y: 29)
                .accessibilityIdentifier("habitatDecorate.decorationCount")
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.9), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("habitatDecorate.canvas")
    }

    private func glassPill(_ text: String, fontSize: CGFloat) -> some View {
        Text(text)
            .font(.custom("Jua", size: fontSize))
            .foregroundStyle(HabitatDecoratePalette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(.white.opacity(0.84), in: Capsule())
            .overlay(Capsule().stroke(.white, lineWidth: 1))
    }

    private var environmentPills: some View {
        HStack(spacing: 8) {
            environmentPill("사막 · 평소")
            environmentPill("열대우림")
            environmentPill("바위 협곡")
            environmentPill("달밤")
            environmentPill("물가")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("habitatDecorate.environments")
    }

    private func environmentPill(_ text: String) -> some View {
        Button {
            selectedEnvironment = text
        } label: {
            Text(text)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(HabitatDecoratePalette.ink.opacity(selectedEnvironment == text ? 1 : 0.72))
                .padding(.horizontal, selectedEnvironment == text ? 12 : 14)
                .padding(.vertical, 7)
                .background {
                    if selectedEnvironment == text {
                        RoundedRectangle(cornerRadius: 99).fill(.white)
                    } else {
                        Capsule().fill(.white.opacity(0.65))
                    }
                }
            .overlay(Capsule().stroke(selectedEnvironment == text ? HabitatDecoratePalette.border : .white, lineWidth: 1))
            .shadow(color: selectedEnvironment == text ? HabitatDecoratePalette.ink.opacity(0.1) : .clear, radius: 4, x: 0, y: 2)
            .fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityAddTraits(selectedEnvironment == text ? .isSelected : [])
        .accessibilityIdentifier("habitatDecorate.environment.\(text)")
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
                        .frame(height: 38)
                        .background {
                            if category == selectedCategory {
                                Capsule().fill(.white)
                                    .overlay(Capsule().stroke(HabitatDecoratePalette.border, lineWidth: 1))
                                    .shadow(color: HabitatDecoratePalette.ink.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category)
                .accessibilityAddTraits(category == selectedCategory ? .isSelected : [])
                .accessibilityIdentifier("habitatDecorate.category.\(category)")
            }
        }
        .padding(3)
        .background(.white.opacity(0.68), in: Capsule())
        .overlay(Capsule().stroke(.white, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("habitatDecorate.categories")
    }

    private func decorationCard(_ title: String, detail: String, asset: String, owned: Bool) -> some View {
        decorationCardContent(title, detail: detail, asset: asset, owned: owned)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("habitatDecorate.item.\(asset)")
    }

    private func decorationCardContent(_ title: String, detail: String, asset: String, owned: Bool) -> some View {
        VStack(spacing: 6) {
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 44)
            Text(title)
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .foregroundStyle(HabitatDecoratePalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.86)
            Text(detail)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(HabitatDecoratePalette.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, owned ? 10 : 12)
        .background {
            if owned {
                RoundedRectangle(cornerRadius: 22).fill(.white)
            } else {
                RoundedRectangle(cornerRadius: 22).fill(.white.opacity(0.72))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white, lineWidth: 1))
        .shadow(color: HabitatDecoratePalette.ink.opacity(owned ? 0.11 : 0.035), radius: owned ? 9 : 4, x: 0, y: 4)
        .contentShape(RoundedRectangle(cornerRadius: 22))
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
                    HabitatItemPurchasePreviewView(onBack: { screen = .decorate })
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
    static let green = Color(red: 42.0 / 255.0, green: 105.0 / 255.0, blue: 87.0 / 255.0)
}
