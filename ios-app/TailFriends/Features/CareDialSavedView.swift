import SwiftUI

struct CareDialSavedView: View {
    let onCalendarTap: () -> Void
    let onRecordsTap: () -> Void

    var body: some View {
        GeometryReader { geometry in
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
        .background(FeedingDialPalette.canvas)
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            topControls
                .frame(height: 36)

            VStack(alignment: .leading, spacing: 0) {
                Text("욱이가 배불러요")
                    .frame(height: 26)
                    .accessibilityIdentifier("careDialSaved.headline")
                Text("다음 급여는 10월 24일")
                    .frame(height: 26)
                    .accessibilityIdentifier("careDialSaved.nextFeeding")
            }
            .font(.custom("Jua", size: 19))
            .tracking(-0.4)
            .foregroundStyle(FeedingDialPalette.primary)
            .padding(.top, 20)

            HStack(spacing: 12) {
                legend("급여", color: FeedingDialPalette.primary)
                legend("탈피", color: FeedingDialPalette.forest)
                legend("체중", color: Color(red: 154 / 255, green: 148 / 255, blue: 137 / 255))
            }
            .frame(height: 14)
            .padding(.top, 8)

            dial
                .frame(width: 342, height: 340)
                .padding(.top, 58)

            infoCards
                .overlay(alignment: .top) { toast.offset(x: -9.5, y: 13) }
                .padding(.top, 10)
                .zIndex(1)

            Button(action: onRecordsTap) {
                Text("기록 보기")
                    .font(.custom("Jua", size: 14))
                    .tracking(-0.2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(FeedingDialPalette.forest, in: Capsule())
                    .overlay { Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1) }
                    .shadow(color: FeedingDialPalette.shadow, radius: 10, x: 0, y: 8)
            }
            .buttonStyle(.plain)
            .padding(.top, 19)
            .accessibilityIdentifier("careDialSaved.records")
        }
    }

    private var topControls: some View {
        HStack {
            HStack(spacing: 0) {
                Text("오늘")
                    .foregroundStyle(FeedingDialPalette.primary)
                    .padding(.horizontal, 13)
                    .frame(height: 28)
                    .background(.white, in: Capsule())
                    .overlay { Capsule().strokeBorder(FeedingDialPalette.separator.opacity(0.9), lineWidth: 1) }
                    .shadow(color: FeedingDialPalette.shadow.opacity(0.6), radius: 4, x: 0, y: 2)
                Text("주간")
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .padding(.horizontal, 12)
                    .frame(height: 26)
            }
            .font(.custom("Jua", size: 12))
            .padding(4)
            .figmaGlass(in: Capsule())

            Spacer()

            Button(action: onCalendarTap) {
                Image("care_dial_saved_calendar")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("캘린더")
            .accessibilityIdentifier("careDialSaved.calendar")
        }
    }

    private func legend(_ title: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6).accessibilityHidden(true)
            Text(title)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(FeedingDialPalette.secondary)
        }
    }

    /// 342×340 영역의 중심이 Figma 다이얼 중심(195, 420)과 같다.
    private var dial: some View {
        ZStack {
            DialDisc(style: .glass, diameter: 300)
                .position(x: 171, y: 170)
            Image("care_dial_saved_ring")
                .resizable()
                .frame(width: 300, height: 300)
                .position(x: 171, y: 170)
            DialDisc(style: .core, diameter: 176)
                .position(x: 171, y: 170)

            VStack(spacing: 4) {
                Text("다음 급여까지")
                    .font(.custom("Jua", size: 15))
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .frame(height: 19)
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("4")
                        .font(.custom("Jua", size: 28))
                        .foregroundStyle(FeedingDialPalette.primary)
                    Text("일")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(FeedingDialPalette.secondary)
                }
                .frame(height: 32)
            }
            .position(x: 171, y: 170)

            dialLabel("0", x: 168, y: 8)
            dialLabel("1일", x: 335, y: 170)
            dialLabel("2일", x: 169, y: 332)
            dialLabel("3일", x: 3, y: 170)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("다음 급여까지 4일")
        .accessibilityIdentifier("careDialSaved.dial")
    }

    private func dialLabel(_ text: String, x: CGFloat, y: CGFloat) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11))
            .foregroundStyle(FeedingDialPalette.tertiary)
            .fixedSize()
            .position(x: x, y: y)
    }

    private var infoCards: some View {
        HStack(spacing: 8) {
            infoCard("마지막 급여", value: "방금")
            infoCard("먹이", value: "귀뚜라미 5")
            infoCard("주기", value: "96시간")
        }
    }

    private func infoCard(_ title: String, value: String) -> some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(FeedingDialPalette.tertiary)
                .frame(height: 14)
            Text(value)
                .font(.custom("Jua", size: 13))
                .tracking(-0.1)
                .foregroundStyle(FeedingDialPalette.primary)
                .frame(height: 19)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 51)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    /// Figma에 "되돌리기" 동작이 없어 모양만 표시한다.
    private var toast: some View {
        let cream = Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255)

        return HStack(spacing: 10) {
            Text("급여 기록을 저장했어요")
                .font(.custom("Jua", size: 13))
                .accessibilityIdentifier("careDialSaved.toast")
            Text("되돌리기")
                .font(.custom("Jua", size: 12))
                .padding(.horizontal, 12)
                .frame(height: 29)
                .background(.white.opacity(0.14), in: Capsule())
        }
        .foregroundStyle(cream)
        .fixedSize()
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .frame(height: 45)
        .background(FeedingDialPalette.primary, in: Capsule())
        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 10)
        .allowsHitTesting(false)
    }
}
