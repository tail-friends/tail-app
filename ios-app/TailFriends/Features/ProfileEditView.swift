import SwiftUI

struct ProfileEditView: View {
    var initialNickname: String = "민준"
    var onBack: () -> Void = {}
    var onSave: (String) -> Void = { _ in }

    @State private var nickname: String
    @State private var isPhotoNoticePresented = false

    init(
        initialNickname: String = "민준",
        onBack: @escaping () -> Void = {},
        onSave: @escaping (String) -> Void = { _ in }
    ) {
        self.initialNickname = initialNickname
        self.onBack = onBack
        self.onSave = onSave
        _nickname = State(initialValue: initialNickname)
    }

    private var isNicknameValid: Bool {
        ProfileNickname.isValid(nickname)
    }

    var body: some View {
        FigmaScreen(title: "프로필 편집", idPrefix: "profileEdit", spacing: 22, onBack: onBack) {
            EmptyView()
        } content: {
            profilePhoto
            nicknameField
        } bottom: {
            FigmaPrimaryButton(title: "저장", identifier: "profileEdit.save", height: 50) {
                guard isNicknameValid else { return }
                onSave(nickname)
                onBack()
            }
            .disabled(!isNicknameValid)
            .opacity(isNicknameValid ? 1 : 0.55)
        }
        .alert("사진 변경 안내", isPresented: $isPhotoNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("프로필 사진 변경은 아직 연결되지 않았어요.")
        }
    }

    private var profilePhoto: some View {
        VStack(spacing: 8) {
            Text(String(initialNickname.prefix(1)))
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(width: 84, height: 84)
                .background(.white, in: Circle())
                .accessibilityLabel("프로필 사진 없음")
                .accessibilityIdentifier("profileEdit.avatar")

            Button {
                isPhotoNoticePresented = true
            } label: {
                CreatureDetailPill(title: "사진 변경", color: CreatureDetailStyle.secondary)
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("profileEdit.changePhoto")
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 10)
    }

    private var nicknameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            VStack(alignment: .leading, spacing: 8) {
                Text("닉네임")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 16)
                    .accessibilityIdentifier("profileEdit.nickname.label")

                TextField("", text: $nickname)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .padding(.horizontal, 17)
                    .frame(minHeight: 48)
                    .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
                    .onChange(of: nickname) { _, value in
                        let limited = ProfileNickname.limited(value)
                        if limited != value { nickname = limited }
                    }
                    .accessibilityLabel("닉네임")
                    .accessibilityHint("2자에서 10자까지 한글, 영문, 숫자를 입력할 수 있어요.")
                    .accessibilityIdentifier("profileEdit.nickname")
            }

            Text(isNicknameValid ? "2–10자, 한글·영문·숫자" : "2–10자, 한글·영문·숫자만 입력할 수 있어요")
                .font(.custom("Jua", size: 11, relativeTo: .caption2))
                .foregroundStyle(isNicknameValid ? CreatureDetailStyle.tertiary : CreatureDetailStyle.clay)
                .frame(minHeight: 14)
                .accessibilityIdentifier("profileEdit.nickname.hint")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum ProfileNickname {
    static func limited(_ value: String) -> String {
        let allowed = value.unicodeScalars.filter { scalar in
            (0xAC00...0xD7A3).contains(scalar.value)
                || (0x41...0x5A).contains(scalar.value)
                || (0x61...0x7A).contains(scalar.value)
                || (0x30...0x39).contains(scalar.value)
        }
        return String(String.UnicodeScalarView(allowed.prefix(10)))
    }

    static func isValid(_ value: String) -> Bool {
        (2...10).contains(value.count) && limited(value) == value
    }
}

struct ProfileEditPreviewHost: View {
    @State private var didReturnFromEditing = false
    @State private var savedNicknameCallback: String?

    var body: some View {
        Group {
            if didReturnFromEditing {
                VStack(spacing: 8) {
                    Text("프로필 편집 미리보기")
                        .font(.custom("Jua", size: 16, relativeTo: .headline))
                        .accessibilityIdentifier("profileEdit.return.title")
                    Text("편집 화면에서 돌아왔어요")
                        .font(.custom("Jua", size: 12, relativeTo: .body))
                        .accessibilityIdentifier("profileEdit.return.message")
                    if let savedNicknameCallback {
                        Text("저장 콜백 확인: \(savedNicknameCallback)")
                            .font(.custom("Jua", size: 12, relativeTo: .body))
                            .accessibilityIdentifier("profileEdit.return.savedNickname")
                    }
                }
                .foregroundStyle(Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0xFA / 255.0, green: 0xF7 / 255.0, blue: 0xF0 / 255.0))
            } else {
                ProfileEditView(
                    onBack: { didReturnFromEditing = true },
                    onSave: { savedNicknameCallback = $0 }
                )
            }
        }
    }
}

#Preview {
    ProfileEditView()
}
