import SwiftUI

struct VetVisitRecordView: View {
    private var onBack: () -> Void

    @State private var hospital = "해든 특수동물병원"
    @State private var visitDate: String
    @State private var symptom = "체중 감소, 활동량 저하"
    @State private var diagnosis = "경미한 장내 기생충"
    @State private var prescription = "구충제 5일분"
    @State private var nextVisitDate = "2026.11.01"
    @State private var makeMedicationSchedule = true
    @State private var visitDateError: String?
    @State private var notice: VetVisitNotice?
    @FocusState private var focusedField: Field?

    init(onBack: @escaping () -> Void = {}, initialVisitDate: String = "2026.10.18") {
        self.onBack = onBack
        _visitDate = State(initialValue: initialVisitDate)
    }

    var body: some View {
        FigmaScreen(title: "진료 기록", idPrefix: "vetVisit", warmY: 552, onBack: onBack) {
            EmptyView()
        } content: {
            field(label: "병원명", text: $hospital, field: .hospital, id: "vetVisit.hospital")
            visitDateField
            field(label: "증상", text: $symptom, field: .symptom, id: "vetVisit.symptom")
            field(label: "진단", text: $diagnosis, field: .diagnosis, id: "vetVisit.diagnosis")
            field(label: "처방", text: $prescription, field: .prescription, id: "vetVisit.prescription")
            medicationScheduleCard
            field(label: "다음 방문일", text: $nextVisitDate, field: .nextVisitDate, id: "vetVisit.nextVisitDate")
            Text("다음 방문일 하루 전에 알려드려요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("vetVisit.reminderSample")
        } bottom: {
            FigmaPrimaryButton(title: "저장", identifier: "vetVisit.save", height: 50, action: savePreview)
                .padding(.bottom, 3)
        }
        .scrollDismissesKeyboard(.interactively)
        .alert(item: $notice) { currentNotice in
            Alert(
                title: Text(currentNotice.title),
                message: Text(currentNotice.message),
                dismissButton: .default(Text("확인"))
            )
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") { focusedField = nil }
            }
        }
    }

    private func field(label: String, text: Binding<String>, field: Field, id: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            FigmaFieldLabel(title: label)
            input(label, text: text, field: field, id: id)
        }
    }

    private var visitDateField: some View {
        VStack(alignment: .leading, spacing: 6) {
            FigmaFieldLabel(title: "방문일", isRequired: true)
            input("방문일", text: $visitDate, field: .visitDate, id: "vetVisit.visitDate")
                .keyboardType(.numbersAndPunctuation)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onChange(of: visitDate) { _, _ in visitDateError = nil }

            if let visitDateError {
                Text(visitDateError)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.clay)
                    .accessibilityIdentifier("vetVisit.visitDate.error")
            }
        }
    }

    private func input(_ label: String, text: Binding<String>, field: Field, id: String) -> some View {
        TextField(label, text: text)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(CreatureDetailStyle.ink)
            .textFieldStyle(.plain)
            .padding(.horizontal, 17)
            .frame(maxWidth: .infinity, minHeight: 49)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
            .focused($focusedField, equals: field)
            .submitLabel(.done)
            .onSubmit { focusedField = nil }
            .accessibilityIdentifier(id)
    }

    private var medicationScheduleCard: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text("처방으로 투약 일정 만들기")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                Text("매일 오후 8시 · 5일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
            }
            Spacer(minLength: 0)
            FigmaSwitch(
                title: "처방으로 투약 일정 만들기, 예시 설정",
                isOn: $makeMedicationSchedule,
                identifier: "vetVisit.medicationSchedule"
            )
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 15)
        .figmaGlass(in: CreatureDetailStyle.card)
    }

    private func savePreview() {
        focusedField = nil
        guard Self.isValidVisitDate(visitDate) else {
            visitDateError = "방문일을 YYYY.MM.DD 형식으로 입력해 주세요."
            focusedField = .visitDate
            return
        }

        notice = VetVisitNotice(
            title: "예시 미리보기",
            message: "입력 내용은 예시이며 실제 진료 기록으로 저장되지 않아요. API 연결 후 사용할 수 있어요."
        )
    }

    static func isValidVisitDate(_ value: String) -> Bool {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy.MM.dd"
        formatter.isLenient = false
        guard let date = formatter.date(from: value) else { return false }
        return formatter.string(from: date) == value
    }

    private enum Field: Hashable {
        case hospital
        case visitDate
        case symptom
        case diagnosis
        case prescription
        case nextVisitDate
    }
}

private struct VetVisitNotice: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

struct VetVisitRecordPreviewHost: View {
    @State private var isShowingForm = true
    @State private var isDisclosurePresented = true

    private let disclosure = "병원명, 방문일, 증상, 진단, 처방과 투약 일정은 Figma 예시예요. 실제 진료 기록이나 의료 판단이 아니며, 저장과 알림은 연결되지 않았어요."

    var body: some View {
        Group {
            if isShowingForm {
                VetVisitRecordView(
                    onBack: { isShowingForm = false },
                    initialVisitDate: ProcessInfo.processInfo.arguments.contains("--preview-vet-visit-record-empty-date")
                        ? ""
                        : "2026.10.18"
                )
            } else {
                VStack(spacing: 14) {
                    Text("11-2 · 진료 기록")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Text(disclosure)
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 0.45, green: 0.43, blue: 0.40))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("vetVisit.preview.disclosure")

                    Button("다시 열기") { isShowingForm = true }
                        .font(.custom("Jua", size: 16))
                        .accessibilityIdentifier("vetVisit.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0))
            }
        }
        .preferredColorScheme(.light)
        .alert("예시 미리보기", isPresented: $isDisclosurePresented) {
            Button("계속 보기", role: .cancel) {}
        } message: {
            Text(disclosure)
        }
    }
}

#Preview {
    VetVisitRecordView()
}
