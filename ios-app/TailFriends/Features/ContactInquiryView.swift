import SwiftUI

struct ContactInquiryView: View {
    var onBack: () -> Void = {}

    @State private var selectedType: InquiryType = .appError
    @State private var title = ""
    @State private var message = ""
    @State private var unavailableAction: UnavailableAction?

    private let characterLimit = InquiryTextLimit.maximumCount

    var body: some View {
        ZStack {
            InquiryPalette.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                navigationHeader
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
                    .padding(.bottom, 18)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        inquiryTypeSection
                        titleSection
                        messageSection
                        attachmentButton
                        Text("답변은 가입한 이메일로 보내드려요")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(InquiryPalette.secondary)
                            .accessibilityIdentifier("inquiry.replyEmailNote")
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 2)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            sendButton
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(InquiryPalette.background.opacity(0.96))
        }
        .alert(item: $unavailableAction) { action in
            Alert(
                title: Text(action.title),
                message: Text(action.message),
                dismissButton: .default(Text("확인"))
            )
        }
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        ZStack {
            Text("문의하기")
                .font(.custom("Jua", size: 15, relativeTo: .headline))
                .foregroundStyle(InquiryPalette.title)
                .accessibilityIdentifier("inquiry.title")

            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(InquiryPalette.title)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("inquiry.back")
                Spacer(minLength: 0)
            }
        }
        .frame(height: 44)
    }

    private var inquiryTypeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("문의 유형", identifier: "inquiry.type.label")

            HStack(spacing: 8) {
                ForEach(InquiryType.allCases) { type in
                    Button {
                        selectedType = type
                    } label: {
                        Text(type.title)
                            .font(.custom("Jua", size: 12, relativeTo: .body))
                            .foregroundStyle(InquiryPalette.title)
                            .padding(.horizontal, 13)
                            .frame(minHeight: 40)
                            .background {
                                Capsule()
                                    .fill(.white.opacity(selectedType == type ? 0.98 : 0.72))
                            }
                            .overlay {
                                if selectedType == type {
                                    Capsule()
                                        .strokeBorder(InquiryPalette.stroke, lineWidth: 1)
                                        .allowsHitTesting(false)
                                }
                            }
                            .shadow(
                                color: selectedType == type ? InquiryPalette.shadow : .clear,
                                radius: 5,
                                x: 0,
                                y: 2
                            )
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(selectedType == type ? "선택됨" : "선택 안 됨")
                    .accessibilityIdentifier("inquiry.type.\(type.rawValue)")
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("제목", identifier: "inquiry.subject.label")

            TextField(
                "",
                text: $title,
                prompt: Text("캐릭터가 생성되지 않아요")
                    .foregroundColor(InquiryPalette.title)
            )
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .foregroundStyle(InquiryPalette.title)
            .textInputAutocapitalization(.sentences)
            .submitLabel(.next)
            .padding(.horizontal, 17)
            .frame(height: 52)
            .background(.white.opacity(0.84))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityLabel("제목")
            .accessibilityIdentifier("inquiry.subject")
        }
    }

    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            sectionLabel("내용", identifier: "inquiry.message.label")

            ZStack(alignment: .topLeading) {
                if message.isEmpty {
                    Text("사진을 올리면 68%에서 멈춰요. 아이폰 15, iOS 18입니다.")
                        .font(.custom("Jua", size: 14, relativeTo: .body))
                        .foregroundStyle(InquiryPalette.title)
                        .padding(.horizontal, 18)
                        .padding(.top, 15)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                TextEditor(text: $message)
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(InquiryPalette.title)
                    .scrollContentBackground(.hidden)
                    .tint(InquiryPalette.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .onChange(of: message) { _, newValue in
                        let limitedMessage = InquiryTextLimit.limited(newValue)
                        if limitedMessage != newValue {
                            message = limitedMessage
                        }
                    }
                    .accessibilityLabel("내용")
                    .accessibilityHint("최대 1000자까지 입력할 수 있어요.")
                    .accessibilityIdentifier("inquiry.message")
            }
            .frame(height: 140)
            .background(.white.opacity(0.84))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            HStack(spacing: 4) {
                Text("\(message.count)")
                    .accessibilityIdentifier("inquiry.message.characterCount")
                Text("/ \(characterLimit)")
            }
            .font(.custom("Jua", size: 10, relativeTo: .caption))
            .foregroundStyle(InquiryPalette.secondary)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("내용 글자 수")
            .accessibilityValue("\(message.count) / \(characterLimit)")
        }
    }

    private var attachmentButton: some View {
        Button {
            unavailableAction = .attachment
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "camera")
                    .font(.system(size: 16, weight: .semibold))
                Text("스크린샷 첨부 (최대 3장)")
                    .font(.custom("Jua", size: 12, relativeTo: .body))
                Spacer(minLength: 0)
            }
            .foregroundStyle(InquiryPalette.title)
            .padding(.horizontal, 17)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .background(.white.opacity(0.84))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("스크린샷 첨부, 최대 3장")
        .accessibilityIdentifier("inquiry.attach")
    }

    private var sendButton: some View {
        Button {
            unavailableAction = .send
        } label: {
            Text("보내기")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(InquiryPalette.accent)
                .clipShape(Capsule())
                .shadow(color: InquiryPalette.shadow, radius: 8, x: 0, y: 4)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("inquiry.send")
    }

    private func sectionLabel(_ title: String, identifier: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(InquiryPalette.secondary)
            .accessibilityIdentifier(identifier)
    }
}

private enum InquiryType: String, CaseIterable, Identifiable {
    case appError
    case character
    case account
    case suggestion

    var id: String { rawValue }

    var title: String {
        switch self {
        case .appError: "앱 오류"
        case .character: "캐릭터"
        case .account: "계정"
        case .suggestion: "제안"
        }
    }
}

private enum UnavailableAction: String, Identifiable {
    case attachment
    case send

    var id: String { rawValue }

    var title: String {
        switch self {
        case .attachment: "첨부 기능 안내"
        case .send: "문의 전송 안내"
        }
    }

    var message: String {
        switch self {
        case .attachment: "스크린샷 접근과 첨부 기능은 아직 연결되지 않았어요."
        case .send: "문의 전송 기능은 아직 연결되지 않았어요. 작성한 내용은 이 화면에 남아 있어요."
        }
    }
}

private enum InquiryPalette {
    static let background = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF0 / 255)
    static let title = Color(red: 0.16, green: 0.16, blue: 0.14)
    static let secondary = Color(red: 0.43, green: 0.41, blue: 0.37)
    static let accent = Color(red: 0.18, green: 0.42, blue: 0.34)
    static let stroke = Color(red: 0.90, green: 0.87, blue: 0.81)
    static let shadow = Color(red: 0.25, green: 0.22, blue: 0.16).opacity(0.10)
}

enum InquiryTextLimit {
    static let maximumCount = 1_000

    static func limited(_ value: String) -> String {
        String(value.prefix(maximumCount))
    }
}

#if DEBUG
struct ContactInquiryPreviewHost: View {
    var body: some View {
        ContactInquiryView(onBack: {})
    }
}
#endif
