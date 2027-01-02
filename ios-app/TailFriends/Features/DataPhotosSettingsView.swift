import SwiftUI

struct DataPhotosSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var keepsOriginalPhotos = true
    @State private var showsDeleteConfirmation = true
    @State private var showsPreviewNotice = false
    @State private var previewNoticeMessage = ""

    var body: some View {
        FigmaScreen(title: "데이터 · 사진", idPrefix: "dataPhotos", onBack: { dismiss() }) {
            EmptyView()
        } content: {
            sectionTitle("원본 사진")
            originalPhotosCard
            if showsDeleteConfirmation { deleteConfirmationCard }
            sectionTitle("기록 내보내기 · 이후")
            exportCard
        } bottom: {
            EmptyView()
        }
        .alert("미리보기", isPresented: $showsPreviewNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(previewNoticeMessage)
        }
    }

    private var originalPhotosCard: some View {
        card {
            row(title: "원본 사진 보관", subtitle: "실사풍 캐릭터 전환 때 다시 올리지 않아도 돼요") {
                FigmaSwitch(title: "원본 사진 보관", isOn: $keepsOriginalPhotos, identifier: "dataPhotos.keepOriginalPhotos")
            }

            Button {
                withAnimation(.easeInOut(duration: 0.18)) { showsDeleteConfirmation = true }
            } label: {
                row(title: "보관 사진 모두 삭제", subtitle: "현재 7장 · 약 2.1MB", color: CreatureDetailStyle.clay) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("dataPhotos.deleteAll")
        }
    }

    private var deleteConfirmationCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("보관한 원본 사진 7장을 지울까요?")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 18)
                .accessibilityIdentifier("dataPhotos.confirmation.title")

            Text("캐릭터와 썸네일은 그대로 남아요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)

            HStack(spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { showsDeleteConfirmation = false }
                } label: {
                    confirmationLabel("취소", color: CreatureDetailStyle.ink)
                        .figmaGlass(in: Capsule(), from: 0.7, to: 0.35)
                }
                .accessibilityIdentifier("dataPhotos.delete.cancel")

                Button(role: .destructive) {
                    previewNoticeMessage = "미리보기에서는 원본 사진을 실제로 삭제하지 않아요."
                    showsPreviewNotice = true
                } label: {
                    confirmationLabel("삭제", color: .white)
                        .background(Color(red: 192 / 255, green: 70 / 255, blue: 58 / 255), in: Capsule())
                        .overlay { Capsule().strokeBorder(CreatureDetailStyle.line, lineWidth: 1) }
                }
                .accessibilityIdentifier("dataPhotos.delete.confirm")
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
        }
        .padding(17)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaAmberGlass(shadowOpacity: 0.06)
    }

    private func confirmationLabel(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 36)
            .contentShape(Rectangle().inset(by: -4))
    }

    private var exportCard: some View {
        card {
            exportRow(title: "CSV로 내보내기", subtitle: "기간: 2026.01.01 – 10.20", identifier: "dataPhotos.export.csv")
            exportRow(title: "수의사용 PDF 리포트", subtitle: "최근 3개월 체중·급여·탈피·진료 요약", identifier: "dataPhotos.export.pdf")
        }
    }

    private func exportRow(title: String, subtitle: String, identifier: String) -> some View {
        Button {
            previewNoticeMessage = "내보내기 기능은 아직 연결되지 않았어요."
            showsPreviewNotice = true
        } label: {
            row(title: title, subtitle: subtitle) {
                Image("my_profile_chevron")
                    .frame(width: 14, height: 14)
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    /// 두 행 사이에 구분선이 있는 Figma 카드.
    private func card<First: View, Second: View>(
        @ViewBuilder rows: () -> TupleView<(First, Second)>
    ) -> some View {
        let (first, second) = rows().value
        return VStack(spacing: 0) {
            first
            CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
            second
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 3)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private func row<Trailing: View>(
        title: String, subtitle: String, color: Color = CreatureDetailStyle.ink,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(color)
                    .frame(minHeight: 19)
                Text(subtitle)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 14)
            }
            Spacer(minLength: 4)
            trailing()
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: 19)
            .padding(.top, 4)
            .accessibilityAddTraits(.isHeader)
    }
}
