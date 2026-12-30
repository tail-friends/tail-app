import SwiftUI

struct UITopRoundedShape: Shape {
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        path.addLine(to: CGPoint(x: 0, y: radius))
        path.addQuadCurve(to: CGPoint(x: radius, y: 0), control: .zero)
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: 0))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: radius),
            control: CGPoint(x: rect.maxX, y: 0)
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct PhotoAddSheetView: View {
    let onClose: () -> Void
    let onCamera: () -> Void
    let onAlbum: () -> Void
    var showsPermissionDenied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(Color(red: 0.88, green: 0.86, blue: 0.82))
                .frame(width: 32, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 11)

            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text("사진 추가")
                        .font(.custom("Jua", size: 16, relativeTo: .title3))
                        .tracking(-0.3)
                        .frame(minHeight: 22)
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
                        .accessibilityAddTraits(.isHeader)
                    Text("캐릭터는 이 사진을 바탕으로 만들어져요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255))
                        .frame(minHeight: 14)
                }

                Spacer()

                Button(action: onClose) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.78))
                        Circle()
                            .stroke(.white.opacity(0.95), lineWidth: 1)
                        Image("icon_close_16")
                            .resizable()
                            .frame(width: 16, height: 16)
                    }
                    .frame(width: 36, height: 36)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("닫기")
                .accessibilityIdentifier("photoAdd.close")
                .padding(-4)
            }
            .frame(minHeight: 36)
            .padding(.top, 20)

            HStack(spacing: 20) {
                choiceButton(
                    title: "카메라로 촬영",
                    identifier: "photoAdd.camera",
                    action: onCamera
                )
                choiceButton(
                    title: "앨범에서 선택",
                    identifier: "photoAdd.album",
                    action: onAlbum
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 30)

            VStack(alignment: .leading, spacing: 10) {
                Text("잘 나오는 사진")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(red: 0.42, green: 0.40, blue: 0.36))
                    .frame(minHeight: 14)

                guidance("위에서 내려다본 전신이 보이게")
                guidance("밝은 곳에서 그림자 없이")
                guidance("배경은 단순할수록 좋아요")
            }
            .padding(17)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.5), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.85), lineWidth: 1)
            }
            .padding(.top, 30)

            Spacer(minLength: 20)

            Button(action: onClose) {
                Text("취소")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
                    .tracking(-0.2)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("photoAdd.cancel")
            .padding(.bottom, 35)
        }
        .padding(.horizontal, 24)
        .background(Color.white)
        .overlay(alignment: .bottom) {
            if showsPermissionDenied {
                FailureToast(
                    message: "사진 접근 권한이 꺼져 있어요 · 설정에서 허용해 주세요",
                    identifier: "photoAdd.permissionToast"
                )
                .padding(.bottom, 81)
            }
        }
    }

    private func choiceButton(
        title: String,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                if identifier == "photoAdd.camera" {
                    Image("creature_detail_manage_camera")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                } else {
                    Image("icon/egg")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                }
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .frame(minHeight: 19)
            }
            // Figma에서 앨범 버튼의 내용은 카메라 버튼보다 6 아래에 있다.
            .offset(y: identifier == "photoAdd.album" ? 6 : 0)
            .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
            .frame(width: 144, height: 81)
            .background {
                if identifier == "photoAdd.camera" {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.white)
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(Color(red: 0.91, green: 0.88, blue: 0.84), lineWidth: 1)
                        }
                        .shadow(color: Color(red: 0.24, green: 0.18, blue: 0.12).opacity(0.12), radius: 8, y: 3)
                } else {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.white.opacity(0.5))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(.white.opacity(0.85), lineWidth: 1)
                        }
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
    }

    private func guidance(_ title: String) -> some View {
        Label {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
                .frame(minHeight: 19)
        } icon: {
            Image("registration_photo_check")
                .resizable()
                .frame(width: 16, height: 16)
        }
        .accessibilityElement(children: .combine)
    }
}
