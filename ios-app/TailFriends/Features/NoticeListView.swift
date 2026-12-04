import SwiftUI

struct NoticeListView: View {
    var onBack: () -> Void = {}

    @State private var selectedNotice: Notice?

    private let notices = [
        Notice(title: "꼬리친구 1.0.1 출시됐어요", date: "2026.11.01", isUnread: true),
        Notice(title: "사진 캐릭터 생성 품질 개선", date: "2026.11.08", isUnread: true),
        Notice(title: "개인정보 처리방침 개정 안내", date: "2026.10.25", isUnread: false),
        Notice(title: "서버 점검 안내 (11/12 02:00–04:00)", date: "2026.10.20", isUnread: false)
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                NoticePalette.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .padding(.bottom, 27)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(Array(notices.enumerated()), id: \.element.id) { index, notice in
                                noticeRow(notice)
                                if index < notices.count - 1 {
                                    Rectangle()
                                        .fill(NoticePalette.divider)
                                        .frame(height: 1)
                                        .padding(.horizontal, 20)
                                        .accessibilityHidden(true)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.94))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                                .allowsHitTesting(false)
                        }
                        .shadow(color: Color(red: 0.33, green: 0.29, blue: 0.18).opacity(0.06), radius: 12, x: 0, y: 6)
                        .padding(.horizontal, 24)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .alert(item: $selectedNotice) { notice in
            Alert(
                title: Text(notice.title),
                message: Text("공지 상세 화면은 준비 중이에요."),
                dismissButton: .default(Text("확인"))
            )
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        ZStack {
            Text("공지사항")
                .font(.custom("Jua", size: 15, relativeTo: .headline))
                .foregroundStyle(NoticePalette.title)
                .accessibilityIdentifier("noticeList.title")

            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(NoticePalette.title)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("noticeList.back")
                Spacer(minLength: 0)
            }
        }
        .frame(height: 44)
    }

    private func noticeRow(_ notice: Notice) -> some View {
        Button {
            selectedNotice = notice
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(notice.title)
                        .font(.custom("Jua", size: 12, relativeTo: .body))
                        .foregroundStyle(NoticePalette.title)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(notice.date)
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(NoticePalette.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if notice.isUnread {
                    Circle()
                        .fill(NoticePalette.title)
                        .frame(width: 5, height: 5)
                        .accessibilityHidden(true)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(NoticePalette.secondary.opacity(0.8))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 63)
            .padding(.horizontal, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(notice.title), \(notice.date)\(notice.isUnread ? ", 읽지 않음" : "")")
        .accessibilityIdentifier("noticeList.row.\(notice.id)")
    }
}

private struct Notice: Identifiable {
    let title: String
    let date: String
    let isUnread: Bool
    var id: String { title }
}

private enum NoticePalette {
    static let background = LinearGradient(
        colors: [Color(red: 0.98, green: 0.97, blue: 0.94), Color(red: 0.98, green: 0.97, blue: 0.94)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let title = Color(red: 0.16, green: 0.16, blue: 0.14)
    static let secondary = Color(red: 0.48, green: 0.47, blue: 0.42)
    static let divider = Color(red: 0.87, green: 0.85, blue: 0.79).opacity(0.65)
}
