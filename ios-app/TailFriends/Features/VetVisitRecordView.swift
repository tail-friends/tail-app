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

    private let ink = Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0)
    private let secondary = Color(red: 0x6B / 255.0, green: 0x67 / 255.0, blue: 0x5E / 255.0)
    private let tertiary = Color(red: 0x73 / 255.0, green: 0x6E / 255.0, blue: 0x65 / 255.0)
    private let forest = Color(red: 0x2F / 255.0, green: 0x6B / 255.0, blue: 0x57 / 255.0)

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 44)
                .accessibilityHidden(true)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    textField(label: "병원명", text: $hospital, field: .hospital, id: "vetVisit.hospital")
                    visitDateField
                    textField(label: "증상", text: $symptom, field: .symptom, id: "vetVisit.symptom")
                    textField(label: "진단", text: $diagnosis, field: .diagnosis, id: "vetVisit.diagnosis")
                    textField(label: "처방", text: $prescription, field: .prescription, id: "vetVisit.prescription")
                    medicationScheduleCard
                    textField(label: "다음 방문일", text: $nextVisitDate, field: .nextVisitDate, id: "vetVisit.nextVisitDate")
                    Text("예시 안내 · 다음 방문일 하루 전에 알려드려요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(tertiary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("vetVisit.reminderSample")
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)
                .padding(.bottom, 18)
            }
            .scrollDismissesKeyboard(.interactively)

            saveButton
                .padding(.horizontal, 24)
                .padding(.bottom, 3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            GeometryReader { geometry in
                Image("vet_visit_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .accessibilityHidden(true)
            }
            .ignoresSafeArea()
        }
        .overlay(alignment: .top) {
            header
                .padding(.horizontal, 24)
                .offset(y: -4)
        }
        .preferredColorScheme(.light)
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

    private var header: some View {
        ZStack {
            Text("진료 기록")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(ink)
                .accessibilityIdentifier("vetVisit.title")

            HStack {
                Button(action: onBack) {
                    Image("vet_visit_back")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .frame(width: 44, height: 44)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("vetVisit.back")

                Spacer(minLength: 0)
                Color.clear.frame(width: 36, height: 36).accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private func textField(label: String, text: Binding<String>, field: Field, id: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(secondary)

            TextField(label, text: text)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(ink)
                .textFieldStyle(.plain)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(height: 49)
                .background(inputSurface)
                .focused($focusedField, equals: field)
                .submitLabel(.done)
                .onSubmit { focusedField = nil }
                .accessibilityIdentifier(id)
        }
    }

    private var visitDateField: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 3) {
                Text("방문일")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(secondary)
                Text("필수")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(ink)
            }

            TextField("방문일", text: $visitDate)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(ink)
                .textFieldStyle(.plain)
                .keyboardType(.numbersAndPunctuation)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(height: 49)
                .background(inputSurface)
                .focused($focusedField, equals: .visitDate)
                .submitLabel(.done)
                .onSubmit { focusedField = nil }
                .onChange(of: visitDate) { _, _ in visitDateError = nil }
                .accessibilityIdentifier("vetVisit.visitDate")

            if let visitDateError {
                Text(visitDateError)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(red: 0.77, green: 0.36, blue: 0.29))
                    .accessibilityIdentifier("vetVisit.visitDate.error")
            }
        }
    }

    private var inputSurface: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(
                        colors: [.white.opacity(0.94), .white.opacity(0.64)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }

    private var medicationScheduleCard: some View {
        Button {
            makeMedicationSchedule.toggle()
        } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("처방으로 투약 일정 만들기")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(ink)
                    Text("예시 · 매일 오후 8시 · 5일")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(tertiary)
                }

                Spacer(minLength: 0)

                if makeMedicationSchedule {
                    Image("vet_visit_switch_on")
                        .resizable()
                        .frame(width: 40, height: 24)
                } else {
                    Capsule()
                        .fill(Color(red: 0.76, green: 0.75, blue: 0.72))
                        .frame(width: 40, height: 24)
                        .overlay(alignment: .leading) {
                            Circle()
                                .fill(.white)
                                .frame(width: 20, height: 20)
                                .padding(2)
                        }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 63)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    .allowsHitTesting(false)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("처방으로 투약 일정 만들기, 예시 설정")
        .accessibilityValue(makeMedicationSchedule ? "켜짐" : "꺼짐")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("vetVisit.medicationSchedule")
    }

    private var saveButton: some View {
        Button(action: savePreview) {
            Text("저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(forest, in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1))
                .shadow(color: Color(red: 0.08, green: 0.07, blue: 0.06).opacity(0.18), radius: 10, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("vetVisit.save")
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
