import SwiftUI

struct CreatureDetailRecordDeleteView: View {
    @Environment(\.dismiss) private var dismiss

    private let onBack: (() -> Void)?
    private let showsHealthWarning: Bool

    @State private var selectedCategory: String?
    @State private var records: [CreatureDetailRecord]
    @State private var armedDeleteID: String?
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""
    @State private var isHealthWarningVisible: Bool

    init(onBack: (() -> Void)? = nil, showsHealthWarning: Bool = false) {
        self.onBack = onBack
        self.showsHealthWarning = showsHealthWarning
        _records = State(initialValue: showsHealthWarning ? Self.healthWarningRecords : CreatureDetailRecord.samples)
        _armedDeleteID = State(initialValue: showsHealthWarning ? nil : "feeding-1016")
        _isHealthWarningVisible = State(initialValue: showsHealthWarning)
    }

    private static let healthWarningRecords = [
        CreatureDetailRecord(id: "feeding-1020", kind: .feeding, detail: "안 먹음", date: "10.20"),
        CreatureDetailRecord(id: "weight-1020-health", kind: .weight, detail: "52.1g · −0.4g", date: "10.20"),
        CreatureDetailRecord(id: "feeding-1016-health", kind: .feeding, detail: "안 먹음", date: "10.16")
    ]

    private let id = "creatureDetailRecordDelete"

    var body: some View {
        CreatureDetailScaffold(
            identifier: "\(id).scroll",
            figmaHeight: showsHealthWarning ? 1481 : 1354,
            warmY: showsHealthWarning ? 787 : 731
        ) {
            CreatureDetailHabitatCard(
                identifier: "\(id).hero",
                idPrefix: id,
                bubble: showsHealthWarning ? "배고파요…" : "오늘 밥 먹는 날!",
                onBack: { if let onBack { onBack() } else { dismiss() } },
                onEdit: { showNotice(title: "수정 미리보기", message: "친구 정보 수정은 준비 중이에요.") }
            )
            CreatureDetailIdentity(idPrefix: id, age: "1년 7개월")
            if isHealthWarningVisible {
                healthWarningCard
            }
            CreatureDetailSummary(identifier: "\(id).metrics", metrics: metrics)
            CreatureDetailCategories(
                identifier: "\(id).categoryPicker", idPrefix: id, selected: selectedCategory
            ) { selectedCategory = $0 }
            CreatureDetailWeightChart(
                identifier: "\(id).weightChart",
                values: showsHealthWarning
                    ? ("최근 52.1g (−0.4g)", "최소 41.0g · 5월", "최대 52.5g · 10월 13일")
                    : ("최근 53.4g (+1.4g)", "최소 41.0g · 5월", "최대 53.4g · 10월 20일")
            )
            CreatureDetailSectionHeader(title: "최근 기록", showAllIdentifier: "\(id).records.all") {
                showNotice(title: "최근 기록", message: "전체 기록 보기는 준비 중이에요.")
            }
            CreatureDetailRecords(
                idPrefix: id,
                records: records,
                armedID: armedDeleteID,
                onConfirmDelete: { recordID in
                    withAnimation(.easeInOut(duration: 0.18)) {
                        records.removeAll { $0.id == recordID }
                        armedDeleteID = nil
                    }
                },
                onDelete: { recordID in
                    withAnimation(.easeInOut(duration: 0.18)) { armedDeleteID = recordID }
                }
            )
            CreatureDetailSectionHeader(title: "관리")
            CreatureDetailManagement(idPrefix: id) { showNotice(title: "준비 중", message: "\($0)은 준비 중이에요.") }
        }
        .preferredColorScheme(.light)
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
    }

    private var metrics: [CreatureDetailMetric] {
        [
            .init(
                id: "\(id).metric.다음 급여", title: "다음 급여",
                value: showsHealthWarning ? "8일 지남" : "오늘",
                detail: showsHealthWarning ? "안 먹음 제외 · 10/8" : "4일 주기",
                color: showsHealthWarning ? CreatureDetailStyle.clay : CreatureDetailStyle.warning
            ),
            .init(id: "\(id).metric.마지막 탈피", title: "마지막 탈피", value: "12일 전", detail: "평균 21일"),
            .init(
                id: "\(id).metric.체중", title: "체중",
                value: showsHealthWarning ? "52.1g" : "53.4g",
                detail: showsHealthWarning ? "−0.4g" : "+1.4g"
            )
        ]
    }

    private var healthWarningCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("거식 경고 · 3번 연속 안 먹었어요")
                        .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                        .tracking(-0.1)
                        .foregroundStyle(CreatureDetailStyle.clay)
                        .frame(minHeight: 19)
                        .accessibilityIdentifier("\(id).healthWarning.title")
                    Text("10/12 · 10/16 · 10/20 안 먹음 기록")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .frame(minHeight: 14)
                        .accessibilityIdentifier("\(id).healthWarning.dates")
                }
                Spacer(minLength: 0)
                warningButton("확인", id: "dismiss") {
                    withAnimation(.easeInOut(duration: 0.18)) { isHealthWarningVisible = false }
                }
            }

            HStack(spacing: 8) {
                warningButton("진료 기록", id: "vetRecord") {
                    showNotice(title: "준비 중", message: "진료 기록은 준비 중이에요.")
                }
                warningButton("사육 가이드", id: "guide") {
                    showNotice(title: "준비 중", message: "사육 가이드는 준비 중이에요.")
                }
            }
        }
        .padding(15)
        .background {
            CreatureDetailStyle.card
                .fill(.ultraThinMaterial)
                .overlay {
                    CreatureDetailStyle.card.fill(
                        LinearGradient(
                            colors: [.white.opacity(0.88), CreatureDetailStyle.amber.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
                .overlay { CreatureDetailStyle.card.strokeBorder(.white, lineWidth: 1) }
                .shadow(color: Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(0.06), radius: 12, x: 0, y: 8)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(id).healthWarning")
    }

    /// 모양은 Figma의 32pt 높이로 두고 누르는 영역만 44pt로 넓힌다.
    private func warningButton(_ title: String, id buttonID: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            CreatureDetailPill(title: title, color: CreatureDetailStyle.secondary)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("\(id).healthWarning.\(buttonID)")
        .padding(.vertical, -6)
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }
}
