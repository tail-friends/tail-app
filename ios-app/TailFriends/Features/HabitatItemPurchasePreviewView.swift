import SwiftUI

struct HabitatItemPurchasePreviewView: View {
    private let onBack: () -> Void
    private let onSetDefault: (() -> Void)?
    @State private var isShowingPurchase = true

    init(onBack: @escaping () -> Void = {}, onSetDefault: (() -> Void)? = nil) {
        self.onBack = onBack
        self.onSetDefault = onSetDefault
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            HabitatDecorateView(
                idPrefix: "habitatItemPurchase",
                onBack: onBack,
                onCorkSelection: showPurchase,
                onSetDefault: onSetDefault
            )

            if isShowingPurchase {
                green.opacity(0.2)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)

                purchaseSheet
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .preferredColorScheme(.light)
    }

    private var purchaseSheet: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(border)
                .frame(width: 32, height: 4)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("코르크 은신처")
                        .font(.custom("Jua", size: 16, relativeTo: .headline))
                        .tracking(-0.3)
                        .foregroundStyle(ink)
                        .frame(minHeight: 23)
                        .accessibilityIdentifier("habitatItemPurchase.sheet.title")
                    Text("은신처 · 사육장당 장식 최대 20개")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(tertiary)
                        .frame(minHeight: 16)
                }
                Spacer()
                Button(action: dismissPurchase) {
                    Image("icon_close_16")
                        .frame(width: 36, height: 36)
                        .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
                        .contentShape(Rectangle().inset(by: -4))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("닫기")
                .accessibilityIdentifier("habitatItemPurchase.close")
            }
            .frame(height: 41)

            Image("habitat_purchase_preview")
                .frame(width: 120, height: 66)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 21)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)

            VStack(spacing: 0) {
                amountRow("가격", value: "300P", id: "price")
                border.frame(height: 1)
                amountRow("보유 포인트", value: "1,240P", id: "ownedPoints")
                border.frame(height: 1)
                amountRow("구매 후", value: "940P", id: "remainingPoints")
            }

            HStack(spacing: 8) {
                Button(action: dismissPurchase) {
                    buttonLabel("취소", color: ink)
                        .figmaGlass(in: Capsule(), from: 0.7, to: 0.35)
                }
                .accessibilityIdentifier("habitatItemPurchase.cancel")

                Button(action: dismissPurchase) {
                    buttonLabel("300P로 구매", color: .white)
                        .background(green, in: Capsule())
                        .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 10, x: 0, y: 8)
                }
                .accessibilityIdentifier("habitatItemPurchase.buy")
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 11)
        .padding(.horizontal, 25)
        .padding(.bottom, 35)
        .frame(maxWidth: .infinity)
        .figmaGlass(
            in: UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32),
            from: 0.94, to: 0.64, isElevated: true
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("habitatItemPurchase.sheet")
    }

    private func buttonLabel(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .tracking(-0.2)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .contentShape(Capsule())
    }

    private func amountRow(_ title: String, value: String, id: String) -> some View {
        HStack(spacing: 12) {
            Text(title).foregroundStyle(ink)
            Spacer(minLength: 0)
            Text(value).foregroundStyle(secondary)
                .accessibilityIdentifier("habitatItemPurchase.\(id)")
        }
        .font(.custom("Jua", size: 13, relativeTo: .body))
        .frame(height: 46)
    }

    private func showPurchase() {
        withAnimation(.easeOut(duration: 0.22)) { isShowingPurchase = true }
    }

    private func dismissPurchase() {
        withAnimation(.easeOut(duration: 0.22)) { isShowingPurchase = false }
    }

    private var ink: Color { Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255) }
    private var secondary: Color { Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255) }
    private var tertiary: Color { Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255) }
    private var border: Color { Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255) }
    private var green: Color { Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255) }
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
