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
        let id = "creatureDetailRecordEmpty"
        return CreatureDetailScaffold(identifier: "\(id).scroll", figmaHeight: 1148, warmY: 521) {
            CreatureDetailHabitatCard(
                identifier: "\(id).hero",
                idPrefix: id,
                onBack: goBack,
                onEdit: { showNotice(title: "수정 미리보기", message: "친구 정보 수정은 준비 중이에요.") }
            )
            CreatureDetailIdentity(idPrefix: id, age: "1년 7개월")
            CreatureDetailSummary(identifier: "\(id).metrics", metrics: [
                .init(id: "\(id).metric.feeding", title: "다음 급여", value: "기록 없음"),
                .init(id: "\(id).metric.molting", title: "마지막 탈피", value: "기록 없음"),
                .init(id: "\(id).metric.weight", title: "체중", value: "기록 없음")
            ])
            CreatureDetailCategories(
                identifier: "\(id).categoryPicker", idPrefix: id, selected: selectedCategory
            ) { selectedCategory = $0 }
            CreatureDetailWeightChart(identifier: "\(id).weightChart")
            CreatureDetailSectionHeader(title: "최근 기록", showAllIdentifier: "\(id).records.all") {
                showNotice(title: "최근 기록", message: "아직 기록이 없어요.")
            }
            emptyRecords
            CreatureDetailSectionHeader(title: "관리")
            CreatureDetailManagement(idPrefix: id) { showNotice(title: "준비 중", message: "\($0)은 준비 중이에요.") }
        }
    }

    private var emptyRecords: some View {
        VStack(spacing: 4) {
            Text("아직 기록이 없어요")
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .tracking(-0.3)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 22)
                .accessibilityIdentifier("creatureDetailRecordEmpty.records.empty.title")
            Text("위 버튼으로 첫 기록을 남겨 보세요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("creatureDetailRecordEmpty.records.empty.message")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 29)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetailRecordEmpty.records.empty")
    }

    private var sampleBody: some View {
        let id = "creatureDetailSample"
        return CreatureDetailScaffold(identifier: "\(id).scroll", figmaHeight: 1354, warmY: 731) {
            CreatureDetailHabitatCard(
                identifier: "\(id).habitat",
                idPrefix: id,
                bubble: "오늘 밥 먹는 날!",
                bubbleOpacity: 0.45,
                onBack: goBack,
                onEdit: { navigate(.edit) },
                onBubble: { navigate(.unavailable("오늘 밥 먹는 날!")) }
            )
            CreatureDetailIdentity(idPrefix: id, age: "2년 3개월")
            CreatureDetailSummary(identifier: "\(id).summary", metrics: [
                .init(
                    id: "\(id).summary.feeding", title: "다음 급여", value: "오늘", detail: "4일 주기",
                    color: CreatureDetailStyle.warning, action: { navigate(.nextFeeding) }
                ),
                .init(
                    id: "\(id).summary.molting", title: "마지막 탈피", value: "12일 전", detail: "평균 21일",
                    action: { navigate(.sheddingHistory) }
                ),
                .init(
                    id: "\(id).summary.weight", title: "체중", value: "53.4g", detail: "+1.4g",
                    action: { navigate(.weightTrend) }
                )
            ])
            CreatureDetailCategories(
                identifier: "\(id).categories", idPrefix: id, faded: ["청소", "환경"]
            ) { category in
                switch category {
                case "급여": navigate(.feedingRecord)
                case "탈피": navigate(.moltingRecord)
                case "체중": navigate(.weightTrend)
                default: navigate(.unavailable("\(category) 기록"))
                }
            }
            CreatureDetailWeightChart(
                identifier: "\(id).weightChart",
                values: ("최근 53.4g (+1.4g)", "최소 41.0g · 5월", "최대 53.4g · 10월 20일")
            )
            CreatureDetailSectionHeader(
                title: "최근 기록", titleIdentifier: "\(id).recent.title", showAllIdentifier: "\(id).records.all"
            ) { navigate(.recordList) }
            CreatureDetailRecords(
                idPrefix: id,
                records: CreatureDetailRecord.samples,
                onOpen: { navigate(.recordDetail) },
                onDelete: { _ in navigate(.deleteRecord) }
            )
            CreatureDetailSectionHeader(title: "관리")
            CreatureDetailManagement(idPrefix: id) { navigate(.unavailable($0)) }
        }
    }

    private func goBack() {
        if let onBack { onBack() } else { dismiss() }
    }

    private func navigate(_ destination: CreatureDetailPreviewDestination) {
        if let onNavigate {
            onNavigate(destination)
        } else {
            showNotice(title: "미리보기", message: "이동 대상 화면은 별도 미리보기로 확인할 수 있어요.")
        }
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }
}
