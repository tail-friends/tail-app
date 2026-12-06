import SwiftUI

struct DataPhotosSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var keepsOriginalPhotos = true
    @State private var showsDeleteConfirmation = true
    @State private var showsPreviewNotice = false
    @State private var previewNoticeMessage = ""

    var body: some View {
        VStack(spacing: 0) {
            navigationHeader
                .padding(.horizontal, 24)
                .padding(.top, 12)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    originalPhotosSection

                    if showsDeleteConfirmation {
                        deleteConfirmationCard
                    }

                    exportSection
                }
                .padding(.horizontal, 24)
                .padding(.top, 22)
                .padding(.bottom, 24)
            }
        }
        .frame(maxWidth: 390)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            ZStack {
                Color(red: 0.98, green: 0.969, blue: 0.941)
                Image("data_photos_background")
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)
            }
            .ignoresSafeArea()
        }
        .preferredColorScheme(.light)
        .alert("미리보기", isPresented: $showsPreviewNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(previewNoticeMessage)
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("데이터 · 사진")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(DataPhotosPalette.title)
                .accessibilityIdentifier("dataPhotos.title")

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(DataPhotosPalette.title)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.72), in: Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("dataPhotos.back")

                Spacer()
                Color.clear.frame(width: 36, height: 36)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private var originalPhotosSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            sectionTitle("원본 사진")

            DataPhotosCard {
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("원본 사진 보관")
                                .font(.custom("Jua", size: 13, relativeTo: .body))
                                .foregroundStyle(DataPhotosPalette.title)
                            Text("실사풍 캐릭터 전환 때 다시 올리지 않아도 돼요")
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(DataPhotosPalette.tertiary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 4)

                        Toggle("원본 사진 보관", isOn: $keepsOriginalPhotos)
                            .labelsHidden()
                            .tint(DataPhotosPalette.toggleOn)
                            .accessibilityLabel("원본 사진 보관")
                            .accessibilityIdentifier("dataPhotos.keepOriginalPhotos")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: 66.5)

                    cardDivider

                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            showsDeleteConfirmation = true
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("보관 사진 모두 삭제")
                                    .font(.custom("Jua", size: 13, relativeTo: .body))
                                    .foregroundStyle(DataPhotosPalette.danger)
                                Text("현재 7장 · 약 2.1MB")
                                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                                    .foregroundStyle(DataPhotosPalette.tertiary)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 16)
                        .frame(minHeight: 66.5)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dataPhotos.deleteAll")
                }
            }
        }
    }

    private var deleteConfirmationCard: some View {
        DataPhotosCard(confirmation: true) {
            VStack(alignment: .leading, spacing: 4) {
                Text("보관한 원본 사진 7장을 지울까요?")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(DataPhotosPalette.title)
                    .accessibilityIdentifier("dataPhotos.confirmation.title")

                Text("캐릭터와 썸네일은 그대로 남아요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(DataPhotosPalette.secondary)

                HStack(spacing: 8) {
                    Button("취소") {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            showsDeleteConfirmation = false
                        }
                    }
                    .buttonStyle(DataPhotosSecondaryButtonStyle())
                    .accessibilityIdentifier("dataPhotos.delete.cancel")

                    Button("삭제", role: .destructive) {
                        previewNoticeMessage = "미리보기에서는 원본 사진을 실제로 삭제하지 않아요."
                        showsPreviewNotice = true
                    }
                    .buttonStyle(DataPhotosDangerButtonStyle())
                    .accessibilityIdentifier("dataPhotos.delete.confirm")
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 24)
        }
    }

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            sectionTitle("기록 내보내기 · 이후")

            DataPhotosCard {
                VStack(spacing: 0) {
                    exportRow(
                        title: "CSV로 내보내기",
                        subtitle: "기간: 2026.01.01 – 10.20",
                        identifier: "dataPhotos.export.csv"
                    )
                    cardDivider
                    exportRow(
                        title: "수의사용 PDF 리포트",
                        subtitle: "최근 3개월 체중·급여·탈피·진료 요약",
                        identifier: "dataPhotos.export.pdf"
                    )
                }
            }
        }
        .padding(.top, 6)
    }

    private func exportRow(title: String, subtitle: String, identifier: String) -> some View {
        Button {
            previewNoticeMessage = "내보내기 기능은 아직 연결되지 않았어요."
            showsPreviewNotice = true
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(DataPhotosPalette.title)
                    Text(subtitle)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(DataPhotosPalette.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DataPhotosPalette.secondary)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .foregroundStyle(DataPhotosPalette.secondary)
    }

    private var cardDivider: some View {
        Rectangle()
            .fill(DataPhotosPalette.divider)
            .frame(height: 1)
            .padding(.horizontal, 16)
            .accessibilityHidden(true)
    }
}

private struct DataPhotosCard<Content: View>: View {
    var confirmation = false
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: confirmation
                                ? [Color.white.opacity(0.88), Color(red: 0.95, green: 0.88, blue: 0.73).opacity(0.75)]
                                : [Color.white.opacity(0.82), Color.white.opacity(0.48)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .shadow(color: Color(red: 0.24, green: 0.20, blue: 0.16).opacity(confirmation ? 0.06 : 0.08), radius: confirmation ? 12 : 16, x: 0, y: confirmation ? 6 : 10)
    }
}

private struct DataPhotosSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .foregroundStyle(DataPhotosPalette.title)
            .frame(maxWidth: .infinity, minHeight: 36)
            .background(.white.opacity(configuration.isPressed ? 0.55 : 0.72), in: Capsule())
            .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
    }
}

private struct DataPhotosDangerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 36)
            .background(DataPhotosPalette.danger.opacity(configuration.isPressed ? 0.82 : 1), in: Capsule())
            .overlay(Capsule().strokeBorder(Color(red: 0.90, green: 0.87, blue: 0.82), lineWidth: 1))
    }
}

private enum DataPhotosPalette {
    static let title = Color(red: 0.17, green: 0.16, blue: 0.14)
    static let secondary = Color(red: 0.42, green: 0.40, blue: 0.37)
    static let tertiary = Color(red: 0.45, green: 0.43, blue: 0.40)
    static let danger = Color(red: 0.75, green: 0.27, blue: 0.22)
    static let divider = Color(red: 0.90, green: 0.88, blue: 0.84)
    static let toggleOn = Color(red: 0.19, green: 0.43, blue: 0.36)
}
