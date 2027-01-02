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
            CareTopControls(
                isWeekSelected: false,
                todayIdentifier: "careDialSaved.period.today",
                weekIdentifier: "careDialSaved.period.week",
                calendarIdentifier: "careDialSaved.calendar",
                onCalendar: onCalendarTap
            )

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
                CareLegendItem(title: "급여", color: FeedingDialPalette.primary)
                CareLegendItem(title: "탈피", color: FeedingDialPalette.forest)
                CareLegendItem(title: "체중", color: CareRecordStyle.weight)
            }
            .frame(height: 14)
            .padding(.top, 8)

            CareDialFace(ring: "care_dial_saved_ring", value: "4", unit: "일")
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("다음 급여까지 4일")
                .accessibilityIdentifier("careDialSaved.dial")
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

    private var infoCards: some View {
        HStack(spacing: 8) {
            CareInfoCard(title: "마지막 급여", value: "방금")
            CareInfoCard(title: "먹이", value: "귀뚜라미 5")
            CareInfoCard(title: "주기", value: "96시간")
        }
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
