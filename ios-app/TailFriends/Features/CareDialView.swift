import SwiftUI

enum CareDialDestination {
    case week
    case calendar
    case feeding

    var noticeMessage: String {
        switch self {
        case .week:
            "07-1 케어 · 주간 화면은 준비 중이에요."
        case .calendar:
            "07-2 캘린더 화면은 준비 중이에요."
        case .feeding:
            "07-3 급여 기록 · 다이얼 화면은 준비 중이에요."
        }
    }
}

struct CareDialView: View {
    let onDestinationTap: (CareDialDestination) -> Void

    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .top) {
                FigmaBackground()

                ScrollView(showsIndicators: false) {
                    content
                        .frame(width: 342)
                        .padding(.top, 62)
                        .padding(.bottom, 96)
                        .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            CareTopControls(
                isWeekSelected: false,
                todayIdentifier: "careDial.period.오늘",
                weekIdentifier: "careDial.period.주간",
                calendarIdentifier: "careDial.calendar",
                onWeek: { onDestinationTap(.week) },
                onCalendar: { onDestinationTap(.calendar) }
            )

            // Figma 줄 높이 26에 맞춘 간격.
            Text("오늘 욱이를\n돌봐줄 시간이에요")
                .font(.custom("Jua", size: 19))
                .tracking(-0.4)
                .lineSpacing(7)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(height: 52)
                .padding(.top, 20)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("careDial.headline")

            HStack(spacing: 12) {
                CareLegendItem(title: "급여", color: CreatureDetailStyle.ink)
                CareLegendItem(title: "탈피", color: CreatureDetailStyle.green)
                CareLegendItem(title: "체중", color: CareRecordStyle.weight)
            }
            .padding(.top, 8)

            CareDialFace(ring: "care_dial_ring", value: "6", unit: "시간", elapsedAngle: 337.5)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("다음 급여까지 6시간, 3일 18시간 경과, 주기 96시간")
                .accessibilityIdentifier("careDial.gauge")
                .padding(.top, 26)

            HStack(spacing: 8) {
                CareInfoCard(title: "마지막 급여", value: "3일 18시간 전")
                    .accessibilityIdentifier("careDial.summary.lastFeeding")
                CareInfoCard(title: "먹이", value: "귀뚜라미 5")
                    .accessibilityIdentifier("careDial.summary.food")
                CareInfoCard(title: "주기", value: "96시간")
                    .accessibilityIdentifier("careDial.summary.period")
            }
            .padding(.top, 42)

            FigmaPrimaryButton(title: "급여 기록하기", identifier: "careDial.feedingButton", height: 50) {
                onDestinationTap(.feeding)
            }
            .padding(.top, 19)
        }
    }
}

/// 케어 화면에서 체중 기록을 나타내는 회색.
enum CareRecordStyle {
    static let weight = Color(red: 161 / 255, green: 156 / 255, blue: 146 / 255)
}

struct FeedingDialView: View {
    let onBack: () -> Void
    let onSave: () -> Void
    @State private var didNotEat: Bool

    init(startsNotEaten: Bool = false, onBack: @escaping () -> Void, onSave: @escaping () -> Void) {
        _didNotEat = State(initialValue: startsNotEaten)
        self.onBack = onBack
        self.onSave = onSave
    }

    private let foods = ["귀뚜라미", "밀웜", "듀비아", "슈퍼웜"]

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                FigmaBackground()

                content
                    .frame(width: min(342, geometry.size.width - 48), alignment: .leading)
                    .padding(.top, 58)

                Button(action: onSave) {
                    Text("저장")
                        .font(.custom("Jua", size: 14))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(FeedingDialPalette.forest, in: Capsule())
                        .overlay {
                            Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1)
                        }
                        .shadow(color: FeedingDialPalette.shadow, radius: 10, x: 0, y: 8)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .accessibilityIdentifier("feedingDial.save")
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(FeedingDialPalette.canvas)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            navigationBar
                .frame(height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text("욱이 · 10월 20일 화요일")
                    .font(.custom("Jua", size: 11))
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .frame(height: 16)
                    .accessibilityIdentifier("feedingDial.date")

                Text("몇 마리 먹였나요?")
                    .font(.custom("Jua", size: 19))
                    .tracking(-0.3)
                    .foregroundStyle(FeedingDialPalette.primary)
                    .frame(height: 26)
                    .accessibilityIdentifier("feedingDial.title")
            }
            .frame(height: 46, alignment: .leading)

            HStack(spacing: 8) {
                ForEach(foods, id: \.self) { food in
                    Text(food)
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(food == "귀뚜라미" ? .white : FeedingDialPalette.secondary)
                        .padding(.horizontal, 14)
                        .frame(height: 35)
                        .background {
                            Capsule()
                                .fill(food == "귀뚜라미" ? FeedingDialPalette.forest : .white.opacity(0.82))
                        }
                        .overlay {
                            Capsule().strokeBorder(.white.opacity(food == "귀뚜라미" ? 0.85 : 1), lineWidth: 1)
                        }
                        .shadow(
                            color: food == "귀뚜라미" ? FeedingDialPalette.shadow : .clear,
                            radius: 8,
                            x: 0,
                            y: 2
                        )
                        .accessibilityLabel(food)
                        .accessibilityValue(food == "귀뚜라미" ? "선택됨" : "선택 안 됨")
                        .accessibilityIdentifier("feedingDial.food.\(food)")
                }
            }
            .frame(height: 35)
            .compositingGroup()
            .opacity(didNotEat ? 0.4 : 1)

            FeedingDialArtwork(didNotEat: didNotEat)
                .frame(height: 340)
                .compositingGroup()
                .opacity(didNotEat ? 0.4 : 1)

            optionsCard
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var navigationBar: some View {
        HStack {
            Button(action: onBack) {
                Image("feeding_dial_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 18))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18).strokeBorder(.white, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("feedingDial.back")

            Spacer()

            Text("급여 기록")
                .font(.custom("Jua", size: 14))
                .foregroundStyle(FeedingDialPalette.primary)
                .accessibilityIdentifier("feedingDial.navigationTitle")

            Spacer()

            Color.clear.frame(width: 36, height: 36)
                .accessibilityHidden(true)
        }
    }

    private var optionsCard: some View {
        VStack(spacing: 0) {
            optionRow(
                title: "안 먹음",
                subtitle: didNotEat ? "안 먹음으로 저장하면 개수는 0이 돼요" : "체크하면 다음 급여일 계산에서 빠져요",
                switchAsset: didNotEat ? "feeding_dial_switch_on_compact" : "feeding_dial_switch_off",
                identifier: "notEaten",
                action: { didNotEat.toggle() }
            )

            Rectangle()
                .fill(FeedingDialPalette.separator)
                .frame(height: 1)

            optionRow(
                title: "칼슘 더스팅",
                subtitle: "오늘 일정과 함께 완료",
                switchAsset: "feeding_dial_switch_on",
                identifier: "calcium",
                action: nil
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(LinearGradient(colors: [.white.opacity(0.78), .white.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22).strokeBorder(.white, lineWidth: 1)
        }
        .shadow(color: FeedingDialPalette.shadow.opacity(0.52), radius: 16, x: 0, y: 12)
    }

    @ViewBuilder
    private func optionRow(
        title: String,
        subtitle: String,
        switchAsset: String,
        identifier: String,
        action: (() -> Void)?
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("Jua", size: 13))
                    .foregroundStyle(FeedingDialPalette.primary)
                    .frame(height: 18)
                    .accessibilityIdentifier("feedingDial.\(identifier).title")

                Text(subtitle)
                    .font(.custom("Jua", size: 11))
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .frame(height: 16)
                    .accessibilityIdentifier("feedingDial.\(identifier).subtitle")
            }

            Spacer(minLength: 8)

            if let action {
                Button(action: action) {
                    Image(switchAsset)
                        .resizable()
                        .frame(width: 40, height: didNotEat ? 24 : 25)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(title)
                .accessibilityValue(didNotEat ? "켬" : "끔")
                .accessibilityIdentifier("feedingDial.\(identifier)")
            } else {
                Image(switchAsset)
                    .resizable()
                    .frame(width: 88, height: 72)
                    .offset(y: 10)
                    .frame(width: 40, height: 24)
                    .accessibilityLabel(title)
                    .accessibilityValue("켬")
                    .accessibilityIdentifier("feedingDial.\(identifier)")
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

private struct FeedingDialArtwork: View {
    let didNotEat: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            DialDisc(style: .glass, diameter: 300)
                .position(x: 171, y: 170)

            // Figma의 급여 다이얼 진행 호는 -135°에서 시작한다.
            DialRing(
                tickCount: 25,
                majorEvery: 2,
                activeTickCount: 11,
                progressStart: -135,
                progressEnd: didNotEat ? nil : -22.5
            )
                .position(x: 171, y: 170)

            DialDisc(style: .core, diameter: 168)
                .position(x: 171, y: 170)

            DialKnob()
                .position(x: didNotEat ? 91.8 : 128.1, y: didNotEat ? 249.2 : 66.5)

            dialLabels

            VStack(spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(didNotEat ? "0" : "5")
                        .font(.custom("Jua", size: 48))
                        .tracking(-0.3)
                        .foregroundStyle(FeedingDialPalette.primary)
                        .accessibilityIdentifier("feedingDial.quantity")

                    Text("마리")
                        .font(.custom("Jua", size: 13))
                        .foregroundStyle(FeedingDialPalette.secondary)
                }
                .frame(height: 54)

                Text("돌려서 개수를 맞춰요")
                    .font(.custom("Jua", size: 11))
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .frame(height: 16)
            }
            .multilineTextAlignment(.center)
            .position(x: 171, y: 170)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(didNotEat ? 0 : 5)마리. 돌려서 개수를 맞춰요")
            .accessibilityIdentifier("feedingDial.quantityGroup")
        }
        .frame(width: 342, height: 340, alignment: .topLeading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feedingDial.dial")
    }

    private var dialLabels: some View {
        ZStack(alignment: .topLeading) {
            dialLabel("0", x: 91, y: 308.5)
            dialLabel("3", x: 16, y: 128.5)
            dialLabel("6", x: 171, y: 10)
            dialLabel("9", x: 326, y: 128.5)
            dialLabel("12", x: 251, y: 308.5)
        }
    }

    private func dialLabel(_ text: String, x: CGFloat, y: CGFloat) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11))
            .foregroundStyle(FeedingDialPalette.secondary)
            .position(x: x, y: y)
            .accessibilityHidden(true)
    }
}

enum FeedingDialPalette {
    static let canvas = Color(.sRGB, red: 250 / 255, green: 247 / 255, blue: 240 / 255, opacity: 1)
    static let forest = Color(.sRGB, red: 47 / 255, green: 107 / 255, blue: 87 / 255, opacity: 1)
    static let primary = Color(.sRGB, red: 43 / 255, green: 42 / 255, blue: 38 / 255, opacity: 1)
    static let secondary = Color(.sRGB, red: 107 / 255, green: 103 / 255, blue: 94 / 255, opacity: 1)
    static let tertiary = Color(.sRGB, red: 115 / 255, green: 110 / 255, blue: 101 / 255, opacity: 1)
    static let positive = Color(.sRGB, red: 228 / 255, green: 238 / 255, blue: 223 / 255, opacity: 1)
    static let separator = Color(.sRGB, red: 230 / 255, green: 225 / 255, blue: 214 / 255, opacity: 1)
    static let shadow = Color(.sRGB, red: 61 / 255, green: 51 / 255, blue: 41 / 255, opacity: 0.16)
}
