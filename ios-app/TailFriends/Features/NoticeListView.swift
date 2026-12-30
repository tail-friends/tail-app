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
        ZStack {
            GeometryReader { geometry in
                Image("privacy_policy_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 20) {
                navigationHeader

                VStack(alignment: .leading, spacing: 4) {
                    Text(notice.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(NoticePalette.title)
                        .accessibilityIdentifier("noticeDetail.title")
                    Text(notice.date)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(NoticePalette.tertiary)
                        .accessibilityIdentifier("noticeDetail.date")
                }
                .fixedSize(horizontal: false, vertical: true)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 12) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0xF3 / 255.0, green: 0xE2 / 255.0, blue: 0xC2 / 255.0),
                                        Color(red: 0xE6 / 255.0, green: 0xE1 / 255.0, blue: 0xD6 / 255.0)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 150)
                            .accessibilityLabel("공지 이미지 자리")
                            .accessibilityIdentifier("noticeDetail.cover")

                        Text("안녕하세요, 꼬리친구 팀이에요. 우리 아이의 하루를 기록하고, 사진 한 장으로 캐릭터를 만드는 꼬리친구가 정식 출시됐어요.")
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .lineSpacing(2)
                            .tracking(-0.1)
                            .foregroundStyle(NoticePalette.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("noticeDetail.body.intro")

                        Text("급여·탈피·체중 기록, 돌봄 주기 알림, 사진 기반 캐릭터를 지금 바로 사용해 보세요. 의견은 마이 › 문의하기로 보내주세요.")
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .lineSpacing(2)
                            .tracking(-0.1)
                            .foregroundStyle(NoticePalette.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("noticeDetail.body.features")
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.ultraThinMaterial)
                    .background(.white.opacity(0.42))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(.white.opacity(0.88), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                    .shadow(color: NoticePalette.shadow, radius: 16, x: 0, y: 8)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)
            .frame(maxWidth: 390, maxHeight: .infinity, alignment: .top)
        }
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image("privacy_policy_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로")
            .accessibilityIdentifier("noticeDetail.back")

            Spacer(minLength: 0)
            Color.clear
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }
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
    static let tertiary = Color(red: 0x73 / 255.0, green: 0x6E / 255.0, blue: 0x65 / 255.0)
    static let shadow = Color(red: 0x3D / 255.0, green: 0x33 / 255.0, blue: 0x29 / 255.0).opacity(0.08)
}
