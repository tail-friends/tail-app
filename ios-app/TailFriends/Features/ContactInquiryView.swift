import SwiftUI

struct ContactInquiryView: View {
    var onBack: () -> Void = {}

    @State private var selectedType: InquiryType = .appError
    @State private var title = ""
    @State private var message = ""
    @State private var unavailableAction: UnavailableAction?

    private let characterLimit = InquiryTextLimit.maximumCount

    var body: some View {
        FigmaScreen(title: "문의하기", idPrefix: "inquiry", spacing: 20, onBack: onBack) {
            EmptyView()
        } content: {
            inquiryTypeSection
            titleSection
            messageSection
            attachmentButton
            Text("답변은 가입한 이메일로 보내드려요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("inquiry.replyEmailNote")
        } bottom: {
            FigmaPrimaryButton(title: "보내기", identifier: "inquiry.send", height: 50) { unavailableAction = .send }
        }
        .scrollDismissesKeyboard(.interactively)
        .alert(item: $unavailableAction) { action in
            Alert(
                title: Text(action.title),
                message: Text(action.message),
                dismissButton: .default(Text("확인"))
            )
        }
    }

    private var inquiryTypeSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("문의 유형", identifier: "inquiry.type.label")

            HStack(spacing: 8) {
                ForEach(InquiryType.allCases) { type in
                    Button { selectedType = type } label: {
                        FigmaChoicePill(title: type.title, isSelected: selectedType == type)
                            .contentShape(Rectangle().inset(by: -4))
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(selectedType == type ? "선택됨" : "선택 안 됨")
                    .accessibilityIdentifier("inquiry.type.\(type.rawValue)")
                }
            }
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("제목", identifier: "inquiry.subject.label", size: 12)

            TextField(
                "",
                text: $title,
                prompt: Text("캐릭터가 생성되지 않아요")
                    .foregroundColor(CreatureDetailStyle.ink)
            )
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(CreatureDetailStyle.ink)
            .textInputAutocapitalization(.sentences)
            .submitLabel(.next)
            .padding(.horizontal, 17)
            .frame(minHeight: 48)
            .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)
            .accessibilityLabel("제목")
            .accessibilityIdentifier("inquiry.subject")
        }
    }

    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("내용", identifier: "inquiry.message.label")

            ZStack(alignment: .topLeading) {
                if message.isEmpty {
                    Text("사진을 올리면 68%에서 멈춰요. 아이폰 15, iOS 18입니다.")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .padding(.horizontal, 17)
                        .padding(.top, 16)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                TextEditor(text: $message)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .scrollContentBackground(.hidden)
                    .tint(CreatureDetailStyle.green)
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
            .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)

            HStack(spacing: 4) {
                Text(verbatim: "\(message.count)")
                    .accessibilityIdentifier("inquiry.message.characterCount")
                // 기기 지역에 따라 1,000이나 1.000으로 바뀌지 않게 한다.
                Text(verbatim: "/ \(characterLimit)")
            }
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.tertiary)
            .frame(minHeight: 14)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("내용 글자 수")
            .accessibilityValue(Text(verbatim: "\(message.count) / \(characterLimit)"))
        }
    }

    private var attachmentButton: some View {
        Button {
            unavailableAction = .attachment
        } label: {
            HStack(spacing: 8) {
                Image("health_photo_check_camera")
                    .renderingMode(.template)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityHidden(true)
                Text("스크린샷 첨부 (최대 3장)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 16)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 15)
            .figmaGlass(in: fieldShape)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("스크린샷 첨부, 최대 3장")
        .accessibilityIdentifier("inquiry.attach")
    }

    private var fieldShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 12)
    }

    private func sectionLabel(_ title: String, identifier: String, size: CGFloat = 11) -> some View {
        Text(title)
            .font(.custom("Jua", size: size, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: size == 12 ? 16 : 14)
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
