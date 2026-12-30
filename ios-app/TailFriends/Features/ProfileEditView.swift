import SwiftUI

struct ProfileEditView: View {
    var initialNickname: String = "민준"
    var onBack: () -> Void = {}
    var onSave: (String) -> Void = { _ in }

    @State private var nickname: String
    @State private var isPhotoNoticePresented = false

    private let ink = Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0)
    private let secondary = Color(red: 0x6B / 255.0, green: 0x67 / 255.0, blue: 0x5E / 255.0)
    private let tertiary = Color(red: 0x73 / 255.0, green: 0x6E / 255.0, blue: 0x65 / 255.0)
    private let forest = Color(red: 0x2F / 255.0, green: 0x6B / 255.0, blue: 0x57 / 255.0)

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

            VStack(spacing: 0) {
                navigationHeader
                    .padding(.horizontal, 24)

                VStack(spacing: 22) {
                    profilePhoto
                    nicknameField
                }
                .padding(.horizontal, 24)
                .padding(.top, 22)
                .frame(maxWidth: 390, alignment: .center)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            saveButton
                .padding(.horizontal, 24)
                .padding(.top, 8)
        }
        .preferredColorScheme(.light)
        .alert("사진 변경 안내", isPresented: $isPhotoNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("프로필 사진 변경은 아직 연결되지 않았어요.")
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("프로필 편집")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(ink)
                .accessibilityIdentifier("profileEdit.title")

            HStack {
                Button(action: onBack) {
                    Image("privacy_policy_back")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("profileEdit.back")

                Spacer(minLength: 0)
                Color.clear
                    .frame(width: 36, height: 36)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private var profilePhoto: some View {
        VStack(spacing: 8) {
            Text(String(initialNickname.prefix(1)))
                .font(.custom("Jua", size: 24, relativeTo: .title2))
                .foregroundStyle(ink)
                .frame(width: 84, height: 84)
                .background(.white.opacity(0.88), in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.92), lineWidth: 1))
                .accessibilityLabel("프로필 사진 없음")
                .accessibilityIdentifier("profileEdit.avatar")

            Button {
                isPhotoNoticePresented = true
            } label: {
                Text("사진 변경")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(secondary)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 36)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
                    .contentShape(Capsule())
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
                    .foregroundStyle(secondary)
                    .accessibilityIdentifier("profileEdit.nickname.label")

                TextField("", text: $nickname)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(ink)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .padding(.horizontal, 16)
                    .frame(height: 48)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(.white.opacity(0.9), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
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
                .foregroundStyle(isNicknameValid ? tertiary : Color(red: 0xB0 / 255.0, green: 0x70 / 255.0, blue: 0x5F / 255.0))
                .accessibilityIdentifier("profileEdit.nickname.hint")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var saveButton: some View {
        Button {
            guard isNicknameValid else { return }
            onSave(nickname)
            onBack()
        } label: {
            Text("저장")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(forest, in: Capsule())
                .shadow(color: .black.opacity(0.16), radius: 10, x: 0, y: 8)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isNicknameValid)
        .opacity(isNicknameValid ? 1 : 0.55)
        .accessibilityIdentifier("profileEdit.save")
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
