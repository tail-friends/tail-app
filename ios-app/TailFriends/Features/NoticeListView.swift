import SwiftUI

struct NoticeListView: View {
    var onBack: () -> Void = {}

    @State private var unavailableNotice: Notice?

    private let notices = [
        Notice(title: "꼬리친구 1.0이 출시됐어요", date: "2026.11.01", isUnread: true),
        Notice(title: "사진 캐릭터 생성 품질 개선", date: "2026.11.08", isUnread: true),
        Notice(title: "개인정보 처리방침 개정 안내", date: "2026.10.25", isUnread: false),
        Notice(title: "서버 점검 안내 (11/12 02:00–04:00)", date: "2026.10.20", isUnread: false)
    ]

    var body: some View {
        NavigationStack {
            FigmaScreen(title: "공지사항", idPrefix: "noticeList", spacing: 20, onBack: onBack) {
                EmptyView()
            } content: {
                FigmaListCard(items: notices, row: noticeRow)
            } bottom: {
                EmptyView()
            }
            .navigationDestination(for: Notice.self) { notice in
                NoticeDetailView(notice: notice)
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(item: $unavailableNotice) { notice in
                Alert(
                    title: Text(notice.title),
                    message: Text("공지 상세 화면은 준비 중이에요."),
                    dismissButton: .default(Text("확인"))
                )
            }
        }
        .preferredColorScheme(.light)
    }

    private func noticeRow(_ notice: Notice) -> some View {
        Group {
            if notice.id == Notice.featuredID {
                NavigationLink(value: notice) {
                    noticeRowContent(notice)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    unavailableNotice = notice
                } label: {
                    noticeRowContent(notice)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func noticeRowContent(_ notice: Notice) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(notice.title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 19)
                Text(notice.date)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if notice.isUnread {
                Circle()
                    .fill(CreatureDetailStyle.ink)
                    .frame(width: 6, height: 6)
            }

            Image("my_profile_chevron")
                .frame(width: 14, height: 14)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(notice.title), \(notice.date)\(notice.isUnread ? ", 읽지 않음" : "")")
        .accessibilityIdentifier("noticeList.row.\(notice.id)")
    }
}

private struct Notice: Hashable, Identifiable {
    static let featuredID = "꼬리친구 1.0이 출시됐어요"

    let title: String
    let date: String
    let isUnread: Bool
    var id: String { title }
}

private struct NoticeDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let notice: Notice

    var body: some View {
        FigmaScreen(title: "", idPrefix: "noticeDetail", spacing: 20, onBack: { dismiss() }) {
            EmptyView()
        } content: {
            VStack(alignment: .leading, spacing: 4) {
                Text(notice.title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityIdentifier("noticeDetail.title")
                Text(notice.date)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("noticeDetail.date")
            }

            VStack(alignment: .leading, spacing: 12) {
                FigmaDiagonalGradient(stops: [
                    .init(color: CreatureDetailStyle.amber, location: 0.25),
                    .init(color: CreatureDetailStyle.line, location: 0.75)
                ])
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .accessibilityElement()
                .accessibilityLabel("공지 이미지 자리")
                .accessibilityIdentifier("noticeDetail.cover")

                FigmaBodyText(
                    text: "안녕하세요, 꼬리친구 팀이에요. 우리 아이의 하루를 기록하고, 사진 한 장으로 캐릭터를 만드는 꼬리친구가 정식 출시됐어요.",
                    identifier: "noticeDetail.body.intro"
                )

                FigmaBodyText(
                    text: "급여·탈피·체중 기록, 돌봄 주기 알림, 사진 기반 캐릭터를 지금 바로 사용해 보세요. 의견은 마이 › 문의하기로 보내주세요.",
                    identifier: "noticeDetail.body.features"
                )
            }
            .padding(21)
            .frame(maxWidth: .infinity, alignment: .leading)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        } bottom: {
            EmptyView()
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
