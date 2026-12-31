import SwiftUI

struct BreedingRecordView: View {
    var onBack: () -> Void

    @State private var isShowingRegistrationNotice = false

    var body: some View {
        FigmaScreen(title: "번식 기록", idPrefix: "breedingRecord", warmY: 525, onBack: onBack) {
            EmptyView()
        } content: {
            HStack(spacing: 8) {
                ForEach(BreedingRecordExamples.participants) { participant in
                    BreedingParticipantCard(participant: participant)
                }
            }
            BreedingFactsCard(rows: BreedingRecordExamples.rows)
            BreedingCountdownNotice()
        } bottom: {
            registrationButton
        }
    }

    private var registrationButton: some View {
        Button {
            isShowingRegistrationNotice = true
        } label: {
            Text("아기 개체 등록")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .tracking(-0.2)
                .foregroundStyle(BreedingRecordPalette.ink)
                .frame(maxWidth: .infinity, minHeight: 50)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64, isElevated: true)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("breedingRecord.registerBaby")
        .alert("등록 안내", isPresented: $isShowingRegistrationNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(BreedingRecordExamples.registrationNotice)
        }
    }
}

struct BreedingRecordPreviewHost: View {
    @State private var isShowingBreedingRecord = true

    var body: some View {
        Group {
            if isShowingBreedingRecord {
                BreedingRecordView(onBack: { isShowingBreedingRecord = false })
            } else {
                VStack(spacing: 12) {
                    Text("16 · 번식 기록")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(BreedingRecordPalette.ink)

                    Text("번식 기록은 Figma 예시이며, 아기 개체 등록은 아직 연결되지 않았어요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(BreedingRecordPalette.tertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("breedingRecord.preview.disclosure")

                    Button("다시 열기") {
                        isShowingBreedingRecord = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("breedingRecord.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0))
            }
        }
        .preferredColorScheme(.light)
    }
}

#Preview {
    BreedingRecordView(onBack: {})
}
