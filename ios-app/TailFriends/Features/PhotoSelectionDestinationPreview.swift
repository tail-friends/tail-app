import SwiftUI

enum PhotoPreviewDestination: String, Identifiable {
    case camera
    case album

    var id: String { rawValue }
}

struct PhotoSelectionDestinationPreview: View {
    let destination: PhotoPreviewDestination
    let onClose: () -> Void
    let onCancel: () -> Void
    let onChooseAnother: () -> Void
    @State private var isManualEditNoticePresented = false

    private var title: String {
        destination == .camera ? "사진을 읽는 중..." : "사진을 찾지 못했어요"
    }

    private var subtitle: String {
        destination == .camera
            ? "먼저 사진 색으로 미리보기를 만들어요"
            : "사진으로 만든 캐릭터예요. 아래에서 직접 고쳐 주세요"
    }

    var body: some View {
        if destination == .camera {
            CharacterGenerationPreview(onClose: onClose, onCancel: onCancel)
        } else {
            albumPreview
        }
    }

    private var albumPreview: some View {
        VStack(spacing: 18) {
            HStack {
                Spacer()
                Button("닫기", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly)
                    .accessibilityIdentifier("photoPreview.close")
            }

            Spacer()

            Image(systemName: destination == .camera ? "camera.macro" : "photo")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Color(red: 0.19, green: 0.42, blue: 0.34))
                .frame(width: 150, height: 150)
                .background(Color.white.opacity(0.8), in: Circle())

            Text(title)
                .font(.custom("Jua", size: 18, relativeTo: .title3))
                .accessibilityIdentifier("photoPreview.title")
            Text(subtitle)
                .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            if destination == .album {
                Button("직접 고치기") {
                    isManualEditNoticePresented = true
                }
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(Color(red: 0.19, green: 0.42, blue: 0.34), in: Capsule())
                .foregroundStyle(.white)
                .accessibilityIdentifier("photoPreview.manualEdit")

                Button("다른 사진 고르기", action: onChooseAnother)
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(.white.opacity(0.8), in: Capsule())
                    .accessibilityIdentifier("photoPreview.chooseAnother")
            } else {
                Button("취소", action: onCancel)
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(.white.opacity(0.8), in: Capsule())
                    .accessibilityIdentifier("photoPreview.cancel")
            }
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [Color(red: 0.98, green: 0.96, blue: 0.93), Color(red: 0.91, green: 0.93, blue: 0.88)],
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
        )
        .preferredColorScheme(.light)
        .alert("직접 고치기 미리보기", isPresented: $isManualEditNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("이 화면은 디자인 미리보기예요. 직접 수정 기능은 아직 연결되지 않았어요.")
        }
    }
}
