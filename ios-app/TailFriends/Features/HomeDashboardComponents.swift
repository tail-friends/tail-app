import SwiftUI

/// Figma 홈의 예시 상태. 02(급여 전)와 04-3(급여 저장 후)은 같은 구성에 간격과 글자 크기만 다르다.
struct HomeDashboardSample {
    let status: String
    let statusDot: Color
    let bubble: String
    /// 말풍선이 카드 안쪽 여백(18pt)에서 더 들어간 거리.
    let bubbleInset: CGSize
    let heroHeight: CGFloat
    let feedingTitle: String
    let feedingDetail: String
    let isCompact: Bool

    /// 02 홈.
    static let hungry = HomeDashboardSample(
        status: "배고픔", statusDot: CreatureDetailStyle.green,
        bubble: "배고파요", bubbleInset: CGSize(width: 24, height: 24), heroHeight: 214,
        feedingTitle: "오늘 급여할 차례예요", feedingDetail: "귀뚜라미 5마리 · 칼슘 더스팅", isCompact: false
    )
    /// 04-3 저장 완료.
    static let fed = HomeDashboardSample(
        status: "배부름", statusDot: CreatureDetailStyle.secondary,
        bubble: "냠냠, 잘 먹었어요", bubbleInset: CGSize(width: 2, height: 2), heroHeight: 232,
        feedingTitle: "다음 급여는 10월 24일이에요", feedingDetail: "오늘 급여 완료 · 귀뚜라미 5마리", isCompact: true
    )
    /// 04, 04-1 기록 추가 시트 뒤에 보이는 홈.
    static let peckish = HomeDashboardSample(
        status: "배고픔", statusDot: CreatureDetailStyle.green,
        bubble: "조금 출출해요", bubbleInset: CGSize(width: 2, height: 2), heroHeight: 232,
        feedingTitle: "오늘 급여할 차례예요", feedingDetail: "귀뚜라미 5마리 · 칼슘 더스팅", isCompact: true
    )
}

struct HomeDashboardHeader: View {
    let identifier: String
    var onNotificationsTap: (() -> Void)?

    var body: some View {
        HStack(spacing: 10) {
            Text("욱")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(CreatureDetailStyle.green, in: Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 1) }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                Text("욱이의 하루")
                    .font(.custom("Jua", size: 20, relativeTo: .title2))
                    .foregroundStyle(CreatureDetailStyle.green)
                    .frame(minHeight: 26)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("\(identifier).title")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HomeBellButton(identifier: "\(identifier).notification", action: onNotificationsTap)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }
}

/// Figma 홈의 알림 버튼(지름 36). 연결된 동작이 없으면 누를 수 없는 표시로 남긴다.
struct HomeBellButton: View {
    let identifier: String
    let action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { icon.contentShape(Rectangle().inset(by: -4)) }
                .buttonStyle(.plain)
                .accessibilityLabel("알림")
                .accessibilityIdentifier(identifier)
        } else {
            icon
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("알림, 준비 중")
                .accessibilityIdentifier(identifier)
        }
    }

    private var icon: some View {
        Image("home_bell")
            .frame(width: 36, height: 36)
            .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
    }
}

struct HomeDashboardHero: View {
    let sample: HomeDashboardSample
    let idPrefix: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("욱이")
                        .font(.custom("Jua", size: 19, relativeTo: .title2))
                        .tracking(-0.4)
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .frame(minHeight: 26)
                    Text("레오파드 게코 · 2살 3개월")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .frame(minHeight: 14)
                }

                Spacer(minLength: 0)

                Text(sample.bubble)
                    .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 16)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .figmaGlass(in: Capsule(), from: 0.94, to: 0.64, isElevated: true)
                    .padding(.top, sample.bubbleInset.height)
                    .padding(.trailing, sample.bubbleInset.width)
                    .accessibilityIdentifier("\(idPrefix).bubble")
            }

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                Circle().fill(sample.statusDot).frame(width: 6, height: 6)
                Text(sample.status)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(idPrefix).status")
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: sample.heroHeight, alignment: .topLeading)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 24), isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).hero")
    }
}

struct HomeDashboardFeedingCard: View {
    let sample: HomeDashboardSample
    let identifier: String

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(sample.feedingTitle)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(.white)
                    .frame(minHeight: 19)
                Text(sample.feedingDetail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(red: 215 / 255, green: 230 / 255, blue: 220 / 255))
                    .frame(minHeight: 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image("home_go_chevron")
                .frame(width: 34, height: 34)
                .background(.white, in: Circle())
                .accessibilityHidden(true)
        }
        .padding(.leading, 18)
        .padding(.trailing, 12)
        .padding(.vertical, 12)
        .background(CreatureDetailStyle.green, in: CreatureDetailStyle.card)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}

struct HomeDashboardMetrics: View {
    let isCompact: Bool
    let idPrefix: String

    var body: some View {
        HStack(alignment: .top, spacing: isCompact ? 10 : 8) {
            card(title: "체중", value: "52", unit: "g", unitSpacing: isCompact ? 2 : 1, identifier: "weight") {
                Image(isCompact ? "home_sparkline_compact" : "home_sparkline")
                    .resizable()
                    .frame(height: isCompact ? 22.5 : 27)
                    .padding(.trailing, -1)
                    .accessibilityHidden(true)
                Text("지난주보다 +2g")
                    .font(.custom("Jua", size: isCompact ? 11 : 10, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .padding(.top, isCompact ? 6 : 1)
            }

            card(title: "탈피", value: "12", unit: "일 전", unitSpacing: isCompact ? 2 : 4, identifier: "molting") {
                HStack(spacing: 3) {
                    ForEach(0..<7, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(index < 4 ? CreatureDetailStyle.ink : CreatureDetailStyle.line)
                            .frame(height: 4)
                    }
                }
                .frame(height: 22)
                .padding(.top, isCompact ? 0 : 2)
                .accessibilityHidden(true)

                HStack(spacing: 5) {
                    Text("예상")
                        .foregroundStyle(CreatureDetailStyle.green)
                        .frame(minHeight: 13)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(CreatureDetailStyle.amber, in: Capsule())
                    Text("약 9일 뒤 탈피")
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                }
                .font(.custom("Jua", size: 10, relativeTo: .caption2))
                .padding(.top, isCompact ? 6 : 2)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).metrics")
    }

    private func card<Content: View>(
        title: String, value: String, unit: String, unitSpacing: CGFloat, identifier: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.secondary)
                Spacer(minLength: 4)
                Image("my_profile_chevron")
                    .frame(width: 14, height: 14)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: isCompact ? 19 : 16)

            HStack(alignment: .firstTextBaseline, spacing: unitSpacing) {
                Text(value)
                    .font(.custom("Jua", size: isCompact ? 28 : 32, relativeTo: .title))
                    .tracking(isCompact ? -1 : 0)
                    .foregroundStyle(CreatureDetailStyle.ink)
                Text(unit)
                    .font(.custom("Jua", size: isCompact ? 12 : 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
            }
            .frame(minHeight: isCompact ? 31 : 35)
            .padding(.top, isCompact ? 6 : 8)
            .padding(.bottom, isCompact ? 6 : 5)

            content()
        }
        .padding(isCompact ? 17 : 16)
        .frame(maxWidth: .infinity, minHeight: isCompact ? nil : 140, alignment: .topLeading)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("\(idPrefix).\(identifier)")
    }
}

struct HomeDashboardRecords: View {
    let idPrefix: String
    let allIdentifier: String
    let spacing: CGFloat
    var onAllTap: (() -> Void)?

    var body: some View {
        VStack(spacing: spacing) {
            HStack {
                Text("최근 기록")
                    .font(.custom("Jua", size: 14, relativeTo: .headline))
                    .tracking(-0.2)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 20)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if let onAllTap {
                    Button(action: onAllTap) {
                        all.contentShape(Rectangle().inset(by: -15))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("전체 기록 보기")
                    .accessibilityIdentifier(allIdentifier)
                } else {
                    all
                        .accessibilityLabel("전체 기록 보기. 준비 중")
                        .accessibilityIdentifier(allIdentifier)
                }
            }
            .padding(.top, 8)

            VStack(spacing: 0) {
                row(icon: "icon/feed", title: "급여", detail: "귀뚜라미 5마리 · 잘 받아먹음", date: "10.17")
                Rectangle()
                    .fill(CreatureDetailStyle.line)
                    .frame(height: 1)
                    .accessibilityHidden(true)
                row(icon: "icon/weight", title: "체중", detail: "52g · +1g", date: "10.13")
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 5)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("\(idPrefix).records.card")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).records")
    }

    private var all: some View {
        Text("전체")
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.tertiary)
            .frame(minHeight: 14)
    }

    private func row(icon: String, title: String, detail: String, date: String) -> some View {
        CreatureRecordRow(asset: icon, title: title, detail: detail, time: date)
            .accessibilityElement(children: .combine)
    }
}
