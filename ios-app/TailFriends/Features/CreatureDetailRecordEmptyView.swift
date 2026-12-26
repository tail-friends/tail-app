import SwiftUI

enum CreatureDetailPreviewDestination {
    case edit
    case nextFeeding
    case sheddingHistory
    case weightTrend
    case feedingRecord
    case moltingRecord
    case recordList
    case recordDetail
    case deleteRecord
    case unavailable(String)
}

struct CreatureDetailRecordEmptyView: View {
    @Environment(\.dismiss) private var dismiss

    var onBack: (() -> Void)? = nil
    var showsSampleContent = false
    var onNavigate: ((CreatureDetailPreviewDestination) -> Void)? = nil

    @State private var selectedCategory: String? = nil
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""

    private let categories: [(title: String, symbol: String)] = [
        ("급여", "ladybug.fill"),
        ("탈피", "square.3.layers.3d"),
        ("체중", "scalemass.fill"),
        ("청소", "drop.fill"),
        ("환경", "thermometer.medium")
    ]
    private let managementItems = ["성장 앨범", "합사 보기", "번식 기록", "쿨링(휴면) 모드"]

    var body: some View {
        Group {
            if showsSampleContent {
                sampleBody
            } else {
                emptyBody
            }
        }
        .preferredColorScheme(.light)
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
    }

    private var emptyBody: some View {
        ZStack {
            RecordEmptyPalette.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    heroCard
                    creatureSummary
                    metricsCard
                    categoryPicker
                    weightChart
                    recentRecordSection
                    managementSection
                }
                .padding(.top, 8)
                .padding(.bottom, 28)
                .frame(maxWidth: 390)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("creatureDetailRecordEmpty.scroll")
        }
    }

    private var sampleBody: some View {
        GeometryReader { geometry in
            ZStack {
                Image("home_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        sampleHabitatCard
                        sampleIdentity
                        sampleSummary
                        sampleCategories
                        sampleWeightChart
                        sampleRecentRecords
                        sampleManagement
                    }
                    .padding(.top, 42)
                    .padding(.bottom, 34)
                    .frame(maxWidth: 390)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity)
                }
                .ignoresSafeArea(edges: .top)
                .accessibilityIdentifier("creatureDetailSample.scroll")
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    private var sampleHabitatCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(recordEmptyHex: 0xE4DDD3))

            Image("creature_detail_photo_placeholder")
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                HStack {
                    Button {
                        if let onBack {
                            onBack()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image("privacy_policy_back")
                            .resizable()
                            .frame(width: 16, height: 16)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.82), in: Circle())
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("뒤로")
                    .accessibilityIdentifier("creatureDetailSample.back")

                    Spacer()

                    Button {
                        navigate(.edit)
                    } label: {
                        Text("수정")
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                            .foregroundStyle(Color(recordEmptyHex: 0x555149))
                            .padding(.horizontal, 14)
                            .frame(minHeight: 34)
                            .background(.white.opacity(0.82), in: Capsule())
                            .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("creatureDetailSample.edit")
                }

                Spacer(minLength: 0)

                HStack {
                    Text("사막 · 평소")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(Color(recordEmptyHex: 0x555149))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 30)
                        .background(.white.opacity(0.64), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))

                    Spacer()
                }
            }
            .padding(11)

            Button {
                navigate(.unavailable("오늘 밥 먹는 날!"))
            } label: {
                Text("오늘 밥 먹는 날!")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(Color(recordEmptyHex: 0x6B675E))
                    .padding(.horizontal, 12)
                    .frame(minHeight: 30)
                    .background(.white.opacity(0.68), in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .opacity(0.45)
            .position(x: 164, y: 88)
            .accessibilityIdentifier("creatureDetailSample.speechBubble")
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailSample.habitat")
    }

    private var sampleIdentity: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("욱이")
                .font(.custom("Jua", size: 24, relativeTo: .title2))
                .tracking(-0.6)
                .foregroundStyle(RecordEmptyPalette.primary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("creatureDetailSample.name")

            Text("레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(RecordEmptyPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("creatureDetailSample.description")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sampleSummary: some View {
        HStack(spacing: 0) {
            sampleMetric(title: "다음 급여", value: "오늘", detail: "4일 주기", id: "feeding") {
                navigate(.nextFeeding)
            }

            sampleMetric(title: "마지막 탈피", value: "12일 전", detail: "평균 21일", id: "molting") {
                navigate(.sheddingHistory)
            }

            sampleMetric(title: "체중", value: "53.4g", detail: "+1.4g", id: "weight") {
                navigate(.weightTrend)
            }
        }
        .padding(6)
        .background(sampleGlass(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailSample.summary")
    }

    private func sampleMetric(
        title: String,
        value: String,
        detail: String,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
                Text(value)
                    .font(.custom("Jua", size: 16, relativeTo: .body))
                    .foregroundStyle(id == "feeding" ? Color(recordEmptyHex: 0x96570C) : RecordEmptyPalette.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text(detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 71, alignment: .leading)
            .padding(.horizontal, 12)
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("creatureDetailSample.summary.\(id)")
    }

    private var sampleCategories: some View {
        HStack(spacing: 0) {
            sampleCategory("급여", asset: "creature_detail_category_feeding", destination: .feedingRecord)
            sampleCategory("탈피", asset: "creature_detail_category_molting", destination: .moltingRecord)
            sampleCategory("체중", asset: "creature_detail_category_weight", destination: .weightTrend)
            sampleCategory("청소", asset: "creature_detail_category_cleaning", destination: .unavailable("청소 기록"))
            sampleCategory("환경", asset: "creature_detail_category_environment", destination: .unavailable("환경 기록"))
        }
        .padding(6)
        .background(sampleGlass(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailSample.categories")
    }

    private func sampleCategory(
        _ title: String,
        asset: String,
        destination: CreatureDetailPreviewDestination
    ) -> some View {
        Button {
            navigate(destination)
        } label: {
            VStack(spacing: 5) {
                Image(asset)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier("creatureDetailSample.category.\(title)")
    }

    private var sampleWeightChart: some View {
        VStack(spacing: 10) {
            HStack {
                Text("체중 변화")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(RecordEmptyPalette.secondary)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Text("최근 53.4g (+1.4g)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
            }

            ZStack(alignment: .topLeading) {
                Image("creature_detail_graph_upper_bound")
                    .offset(y: 14)
                Image("creature_detail_graph_lower_bound")
                    .offset(y: 104)
                Image("creature_detail_graph_curve")
                    .offset(x: 5, y: 13)
                Image("creature_detail_graph_endpoint_outline")
                    .offset(x: 288, y: 9)
                Image("creature_detail_graph_endpoint_dot")
                    .offset(x: 292, y: 13)
            }
            .frame(width: 304, height: 120, alignment: .topLeading)
            .accessibilityHidden(true)
            .accessibilityIdentifier("creatureDetailSample.weightChart.graph")

            HStack {
                Text("최소 41.0g · 5월")
                Spacer()
                Text("최대 53.4g · 10월 20일")
            }
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(RecordEmptyPalette.tertiary)
        }
        .padding(18)
        .background(sampleGlass(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailSample.weightChart")
    }

    private var sampleRecentRecords: some View {
        VStack(spacing: 10) {
            HStack {
                Text("최근 기록")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(RecordEmptyPalette.primary)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("creatureDetailSample.recent.title")

                Spacer()

                Button {
                    navigate(.recordList)
                } label: {
                    Text("전체 보기")
                        .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                        .tracking(-0.2)
                        .foregroundStyle(RecordEmptyPalette.tertiary)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureDetailSample.records.all")
            }
            .padding(.top, 4)

            VStack(spacing: 0) {
                sampleRecordRow(title: "체중", detail: "53.4g · +1.4g", date: "10.20", asset: "creature_detail_recent_weight", index: 0)
                sampleRecordDivider
                sampleRecordRow(title: "급여", detail: "귀뚜라미 5마리", date: "10.16", asset: "creature_detail_recent_feeding", index: 1)
                sampleRecordDivider
                sampleRecordRow(title: "체중", detail: "52.0g · +0.5g", date: "10.13", asset: "creature_detail_recent_weight", index: 2)
            }
            .padding(.leading, 16)
            .padding(.trailing, 10)
            .padding(.vertical, 4)
            .background(sampleGlass(cornerRadius: 22))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("creatureDetailSample.records")
        }
    }

    private var sampleRecordDivider: some View {
        Rectangle()
            .fill(Color(recordEmptyHex: 0xE6E1D6))
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func sampleRecordRow(title: String, detail: String, date: String, asset: String, index: Int) -> some View {
        HStack(spacing: 4) {
            Button {
                navigate(.recordDetail)
            } label: {
                HStack(spacing: 14) {
                    Image(asset)
                        .frame(width: 34, height: 34)
                        .background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(.white.opacity(0.92), lineWidth: 1)
                        }
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .tracking(-0.1)
                            .foregroundStyle(RecordEmptyPalette.primary)
                        Text(detail)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(RecordEmptyPalette.secondary)
                    }

                    Spacer(minLength: 4)

                    Text(date)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(RecordEmptyPalette.tertiary)
                }
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("creatureDetailSample.record.\(index)")

            Button {
                navigate(.deleteRecord)
            } label: {
                Image("creature_detail_recent_delete")
                    .frame(width: 26, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(date) \(title) 기록 삭제")
            .accessibilityIdentifier("creatureDetailSample.record.delete.\(index)")
        }
    }

    private var sampleManagement: some View {
        VStack(spacing: 10) {
            HStack {
                Text("관리")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(RecordEmptyPalette.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
            }
            .padding(.top, 4)

            VStack(spacing: 0) {
                sampleManagementRow("성장 앨범", asset: "creature_detail_manage_camera")
                sampleManagementRow("합사 보기", asset: "creature_detail_manage_home")
                sampleManagementRow("번식 기록", asset: "creature_detail_manage_egg")
                sampleManagementRow("쿨링(휴면) 모드", asset: "creature_detail_manage_thermo")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 4)
            .background(sampleGlass(cornerRadius: 22))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("creatureDetailSample.management")
        }
    }

    private func sampleManagementRow(_ title: String, asset: String) -> some View {
        Button {
            navigate(.unavailable(title))
        } label: {
            HStack(spacing: 10) {
                Image(asset)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(RecordEmptyPalette.primary)
                Spacer(minLength: 6)
                Text("준비 중")
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color(recordEmptyHex: 0xF3EFE6), in: Capsule())
                Image("creature_detail_manage_chevron")
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("creatureDetailSample.management.\(title)")
    }

    private func sampleGlass(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [.white.opacity(0.78), .white.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
            .shadow(
                color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(20 / 255),
                radius: 32,
                x: 0,
                y: 12
            )
    }

    private func navigate(_ destination: CreatureDetailPreviewDestination) {
        if let onNavigate {
            onNavigate(destination)
        } else {
            showNotice(title: "미리보기", message: "이동 대상 화면은 별도 미리보기로 확인할 수 있어요.")
        }
    }

    private var heroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(RecordEmptyPalette.photoPlaceholder)

            PhotoPlaceholderMark(color: RecordEmptyPalette.photoPlaceholderMark)

            VStack(spacing: 8) {
                HStack {
                    Button {
                        if let onBack {
                            onBack()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(RecordEmptyPalette.primary)
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.82), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("뒤로")
                    .accessibilityIdentifier("creatureDetailRecordEmpty.back")

                    Spacer()

                    Button {
                        showNotice(title: "수정 미리보기", message: "친구 정보 수정은 준비 중이에요.")
                    } label: {
                        Text("수정")
                            .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                            .foregroundStyle(RecordEmptyPalette.primary)
                            .frame(minWidth: 60, minHeight: 44)
                            .background(.white.opacity(0.82), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("creatureDetailRecordEmpty.edit")
                }

                Spacer(minLength: 0)

                HStack {
                    Text("사막 · 평소")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(RecordEmptyPalette.primary)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 30)
                        .background(.white.opacity(0.84), in: Capsule())
                    Spacer()
                }
            }
            .padding(12)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(.white.opacity(0.78), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.hero")
    }

    private var creatureSummary: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("욱이")
                .font(.custom("Jua", size: 20, relativeTo: .title2))
                .foregroundStyle(RecordEmptyPalette.primary)
                .accessibilityAddTraits(.isHeader)

            Text("레오파드 게코 · 탄제린 · 수컷 · 생후 1년 7개월")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(RecordEmptyPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("creatureDetailRecordEmpty.description")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var metricsCard: some View {
        HStack(spacing: 0) {
            metric(title: "다음 급여", identifier: "feeding")
            metricDivider
            metric(title: "마지막 탈피", identifier: "molting")
            metricDivider
            metric(title: "체중", identifier: "weight")
        }
        .padding(.vertical, 15)
        .background(RecordEmptyPalette.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.85), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.metrics")
    }

    private var metricDivider: some View {
        Rectangle()
            .fill(RecordEmptyPalette.divider)
            .frame(width: 1, height: 42)
            .accessibilityHidden(true)
    }

    private func metric(title: String, identifier: String) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(RecordEmptyPalette.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Text("기록 없음")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(RecordEmptyPalette.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("creatureDetailRecordEmpty.metric.\(identifier).value")
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("creatureDetailRecordEmpty.metric.\(identifier)")
    }

    private var categoryPicker: some View {
        HStack(spacing: 2) {
            ForEach(categories, id: \.title) { category in
                let isSelected = selectedCategory == category.title
                Button {
                    selectedCategory = category.title
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: category.symbol)
                            .font(.system(size: 15, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(category.title)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                    }
                    .foregroundStyle(isSelected ? RecordEmptyPalette.forest : RecordEmptyPalette.primary)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .contentShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category.title)
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("creatureDetailRecordEmpty.category.\(category.title)")
            }
        }
        .padding(4)
        .background(RecordEmptyPalette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.categoryPicker")
    }

    private var weightChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("체중 변화")
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .foregroundStyle(RecordEmptyPalette.primary)
                .accessibilityAddTraits(.isHeader)

            Text("체중을 두 번 이상 기록하면 그래프가 그려져요")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(RecordEmptyPalette.secondary)
                .frame(maxWidth: .infinity, minHeight: 68)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("creatureDetailRecordEmpty.weightChart.empty")
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 132)
        .background(RecordEmptyPalette.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.weightChart")
    }

    private var recentRecordSection: some View {
        VStack(spacing: 10) {
            HStack {
                Text("최근 기록")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(RecordEmptyPalette.primary)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Button {
                    showNotice(title: "최근 기록", message: "아직 기록이 없어요.")
                } label: {
                    HStack(spacing: 4) {
                        Text("전체 보기")
                        Image(systemName: "chevron.right")
                            .accessibilityHidden(true)
                    }
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureDetailRecordEmpty.records.all")
            }

            VStack(spacing: 4) {
                Text("아직 기록이 없어요")
                    .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                    .foregroundStyle(RecordEmptyPalette.primary)
                    .accessibilityIdentifier("creatureDetailRecordEmpty.records.empty.title")

                Text("위 버튼으로 첫 기록을 남겨 보세요")
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(RecordEmptyPalette.secondary)
                    .accessibilityIdentifier("creatureDetailRecordEmpty.records.empty.message")
            }
            .frame(maxWidth: .infinity, minHeight: 96)
            .background(RecordEmptyPalette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("creatureDetailRecordEmpty.records.empty")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.records")
    }

    private var managementSection: some View {
        VStack(spacing: 10) {
            HStack {
                Text("관리")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(RecordEmptyPalette.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
            }

            VStack(spacing: 0) {
                ForEach(Array(managementItems.enumerated()), id: \.offset) { item in
                    let index = item.offset
                    let title = item.element
                    Button {
                        showNotice(title: "준비 중", message: "\(title)은 준비 중이에요.")
                    } label: {
                        HStack {
                            Text(title)
                                .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                                .foregroundStyle(RecordEmptyPalette.primary)
                            Spacer()
                            Text("준비 중")
                                .font(.custom("Jua", size: 9, relativeTo: .caption2))
                                .foregroundStyle(RecordEmptyPalette.tertiary)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(RecordEmptyPalette.tertiary)
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: 52)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("creatureDetailRecordEmpty.management.\(index)")

                    if index < managementItems.count - 1 {
                        Divider().overlay(RecordEmptyPalette.line).padding(.leading, 14)
                    }
                }
            }
            .background(RecordEmptyPalette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.managementSection")
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }
}

private enum RecordEmptyPalette {
    static let canvas = Color(recordEmptyHex: 0xFAF7F0)
    static let primary = Color(recordEmptyHex: 0x2B2A26)
    static let secondary = Color(recordEmptyHex: 0x6B675E)
    static let tertiary = Color(recordEmptyHex: 0x8B857A)
    static let forest = Color(recordEmptyHex: 0x2F6B57)
    static let card = Color.white.opacity(0.82)
    static let line = Color(recordEmptyHex: 0xE7E1D6)
    static let divider = Color(recordEmptyHex: 0xE7E1D6).opacity(0.8)
    static let photoPlaceholder = Color(recordEmptyHex: 0xE4DDD3)
    static let photoPlaceholderMark = Color(recordEmptyHex: 0x9C968D)
}

private struct PhotoPlaceholderMark: View {
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .stroke(color, lineWidth: 1.25)
                .frame(width: 21, height: 16)

            Path { path in
                path.move(to: CGPoint(x: 5, y: 14))
                path.addLine(to: CGPoint(x: 9, y: 9))
                path.addLine(to: CGPoint(x: 12, y: 12))
                path.addLine(to: CGPoint(x: 16, y: 8))
                path.addLine(to: CGPoint(x: 20, y: 14))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 1.25, lineCap: .round, lineJoin: .round))
            .frame(width: 25, height: 20)

            Circle()
                .fill(color)
                .frame(width: 2.5, height: 2.5)
                .offset(x: 5, y: -4)
        }
        .frame(width: 25, height: 20)
        .accessibilityHidden(true)
    }
}

private extension Color {
    init(recordEmptyHex hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
