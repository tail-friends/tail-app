import SwiftUI

struct HabitatItemPurchasePreviewView: View {
    private let onBack: () -> Void
    @State private var isShowingPurchase = true

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            store

            if isShowingPurchase {
                Color(red: 0.10, green: 0.25, blue: 0.19)
                    .opacity(0.23)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)

                purchaseSheet
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255))
        .ignoresSafeArea(edges: .bottom)
        .preferredColorScheme(.light)
    }

    private var store: some View {
        ZStack {
            GeometryReader { proxy in
                Image("habitat_purchase_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                navigationHeader
                    .padding(.top, 4)
                habitatPreview
                    .padding(.top, 12)
                habitatThemes
                    .padding(.top, 14)
                categoryPicker
                    .padding(.top, 14)
                decorationSection
                    .padding(.top, 14)
                Spacer(minLength: 16)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 390)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("사육장 꾸미기")
                .font(.custom("Jua", size: 14))
                .foregroundStyle(ink)
                .accessibilityIdentifier("habitatItemPurchase.title")
            HStack {
                Button(action: onBack) {
                    Image("health_care_temperature_humidity_back")
                        .resizable()
                        .frame(width: 6, height: 10)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.76), in: Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("habitatItemPurchase.back")
                Spacer()
                Text("1,240P")
                    .font(.custom("Jua", size: 12))
                    .foregroundStyle(green)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.75), in: Capsule())
                    .accessibilityIdentifier("habitatItemPurchase.points")
            }
        }
        .frame(height: 44)
    }

    private var habitatPreview: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(red: 236 / 255, green: 229 / 255, blue: 215 / 255))

            Image("habitat_purchase_rock")
                .resizable()
                .frame(width: 70, height: 34)
                .position(x: 229, y: 47)
            Image("habitat_purchase_plant")
                .resizable()
                .frame(width: 40, height: 60)
                .position(x: 29, y: 48)
            Image("habitat_purchase_cave")
                .resizable()
                .frame(width: 80, height: 44)
                .position(x: 95, y: 65)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(green, style: StrokeStyle(lineWidth: 1.2, dash: [4, 4]))
                        .frame(width: 90, height: 54)
                        .position(x: 95, y: 65)
                }
            Image("habitat_purchase_photo_icon")
                .resizable()
                .frame(width: 28, height: 24)
                .position(x: 171, y: 115)
            Text("장식 3/20")
                .font(.custom("Jua", size: 10))
                .foregroundStyle(ink.opacity(0.7))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.white.opacity(0.8), in: Capsule())
                .position(x: 295, y: 18)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.9), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("habitatItemPurchase.habitat")
    }

    private var habitatThemes: some View {
        HStack(spacing: 8) {
            themeChip("사막 · 평소", selected: true)
            themeChip("열대우림")
            themeChip("바위 협곡")
            themeChip("달밤")
            themeChip("물가")
        }
        .accessibilityIdentifier("habitatItemPurchase.themes")
    }

    private func themeChip(_ title: String, selected: Bool = false) -> some View {
        Text(title)
            .font(.custom("Jua", size: 10))
            .foregroundStyle(selected ? green : ink.opacity(0.62))
            .padding(.horizontal, 9)
            .padding(.vertical, 8)
            .background(selected ? green.opacity(0.11) : .white.opacity(0.73), in: Capsule())
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }

    private var categoryPicker: some View {
        HStack(spacing: 0) {
            ForEach(["유목", "식물", "은신처", "배경"], id: \.self) { category in
                Text(category)
                    .font(.custom("Jua", size: 12))
                    .foregroundStyle(category == "은신처" ? .white : ink.opacity(0.64))
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background {
                        if category == "은신처" {
                            Capsule().fill(green)
                                .shadow(color: green.opacity(0.16), radius: 4, x: 0, y: 2)
                        }
                    }
                    .accessibilityIdentifier("habitatItemPurchase.category.\(category)")
            }
        }
        .padding(4)
        .background(.white.opacity(0.72), in: Capsule())
        .accessibilityIdentifier("habitatItemPurchase.categories")
    }

    private var decorationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("은신처")
                    .font(.custom("Jua", size: 13))
                    .foregroundStyle(ink)
                Spacer()
                Text("보유 포인트 1,240P")
                    .font(.custom("Jua", size: 10))
                    .foregroundStyle(ink.opacity(0.6))
            }
            HStack(spacing: 8) {
                itemCard("모래 동굴", state: "보유", asset: "habitat_purchase_cave")
                itemCard("코르크 은신처", state: "300P", asset: "habitat_purchase_cork", selected: true)
                itemCard("돌 은신처", state: "450P", asset: "habitat_purchase_stone")
            }
            Text("사육장 장식은 최대 20개까지 둘 수 있어요.")
                .font(.custom("Jua", size: 9))
                .foregroundStyle(ink.opacity(0.58))
        }
    }

    private func itemCard(_ title: String, state: String, asset: String, selected: Bool = false) -> some View {
        VStack(spacing: 6) {
            Image(asset).resizable().scaledToFit().frame(width: 64, height: 40)
            Text(title).font(.custom("Jua", size: 9)).lineLimit(1)
            Text(state).font(.custom("Jua", size: 9)).foregroundStyle(selected ? green : ink.opacity(0.6))
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity)
        .frame(height: 104)
        .background(.white.opacity(0.77), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? green.opacity(0.7) : .white, lineWidth: 1))
        .accessibilityIdentifier("habitatItemPurchase.item.\(title)")
    }

    private var purchaseSheet: some View {
        VStack(spacing: 0) {
            Capsule().fill(ink.opacity(0.18)).frame(width: 36, height: 4).padding(.top, 10)
            Text("코르크 은신처")
                .font(.custom("Jua", size: 17))
                .foregroundStyle(ink)
                .padding(.top, 18)
                .accessibilityIdentifier("habitatItemPurchase.sheet.title")
            Text("은신처 · 사육장 장식 최대 20개")
                .font(.custom("Jua", size: 11))
                .foregroundStyle(ink.opacity(0.57))
                .padding(.top, 6)
            Image("habitat_purchase_preview")
                .resizable()
                .frame(width: 120, height: 66)
                .padding(.top, 17)
                .padding(.bottom, 17)
            VStack(spacing: 0) {
                amountRow("가격", value: "300P", id: "price")
                Divider().overlay(ink.opacity(0.09))
                amountRow("보유 포인트", value: "1,240P", id: "ownedPoints")
                Divider().overlay(ink.opacity(0.09))
                amountRow("구매 후", value: "940P", id: "remainingPoints", emphasized: true)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
            .background(.white.opacity(0.5), in: RoundedRectangle(cornerRadius: 18))
            .padding(.horizontal, 24)
            .padding(.bottom, 20)

            HStack(spacing: 10) {
                Button(action: dismissPurchase) {
                    Text("취소")
                        .font(.custom("Jua", size: 14))
                        .foregroundStyle(ink.opacity(0.74))
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(.white.opacity(0.78), in: Capsule())
                        .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
                }
                .accessibilityIdentifier("habitatItemPurchase.cancel")

                Button(action: dismissPurchase) {
                    Text("300P로 구매")
                        .font(.custom("Jua", size: 14))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(green, in: Capsule())
                        .shadow(color: green.opacity(0.16), radius: 6, x: 0, y: 3)
                }
                .accessibilityIdentifier("habitatItemPurchase.buy")
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: 390)
        .frame(maxWidth: .infinity)
        .frame(height: 469, alignment: .top)
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(LinearGradient(colors: [.white.opacity(0.92), .white.opacity(0.80)], startPoint: .top, endPoint: .bottom))
                .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.95)).frame(height: 1) }
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30))
                .shadow(color: ink.opacity(0.12), radius: 16, x: 0, y: -7)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("habitatItemPurchase.sheet")
    }

    private func amountRow(_ title: String, value: String, id: String, emphasized: Bool = false) -> some View {
        HStack {
            Text(title).font(.custom("Jua", size: 12)).foregroundStyle(ink.opacity(0.67))
            Spacer()
            Text(value).font(.custom("Jua", size: 13)).foregroundStyle(emphasized ? green : ink)
                .accessibilityIdentifier("habitatItemPurchase.\(id)")
        }
        .frame(height: 39)
    }

    private func dismissPurchase() {
        withAnimation(.easeOut(duration: 0.22)) { isShowingPurchase = false }
    }

    private var ink: Color { Color(red: 0.20, green: 0.19, blue: 0.16) }
    private var green: Color { Color(red: 0.16, green: 0.42, blue: 0.34) }
}

#if DEBUG
struct HabitatItemPurchasePreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                HabitatItemPurchasePreviewView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 14) {
                    Text("12-4 · 아이템 구매")
                        .font(.custom("Jua", size: 18))
                    Text("포인트와 장식은 Figma 예시예요. 실제 포인트 차감이나 장식 지급은 되지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("habitatItemPurchase.disclosure")
                    Button("다시 열기") { isShowingScreen = true }
                        .font(.custom("Jua", size: 16))
                        .accessibilityIdentifier("habitatItemPurchase.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255))
            }
        }
        .preferredColorScheme(.light)
    }
}
#endif
