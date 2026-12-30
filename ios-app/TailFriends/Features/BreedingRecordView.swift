import SwiftUI

struct BreedingRecordView: View {
    var onBack: () -> Void

    @State private var isShowingRegistrationNotice = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header
                    .padding(.bottom, 18)

                HStack(spacing: 8) {
                    ForEach(BreedingRecordExamples.participants) { participant in
                        BreedingParticipantCard(participant: participant)
                    }
                }
                .padding(.bottom, 18)

                BreedingFactsCard(rows: BreedingRecordExamples.rows)
                    .padding(.bottom, 18)

                BreedingCountdownNotice()
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .background {
            Image("breeding_record_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            registrationButton
                .frame(maxWidth: 342)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity)
                .background {
                    LinearGradient(
                        colors: [
                            Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0).opacity(0.72),
                            Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                }
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("breeding_record_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(BreedingRecordSurface(cornerRadius: 18))
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("breedingRecord.back")

            Spacer(minLength: 0)

            Text("번식 기록")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .foregroundStyle(BreedingRecordPalette.ink)
                .accessibilityIdentifier("breedingRecord.title")
                .allowsHitTesting(false)

            Spacer(minLength: 0)

            Color.clear
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private var registrationButton: some View {
        Button {
            isShowingRegistrationNotice = true
        } label: {
            Text("아기 개체 등록")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .foregroundStyle(BreedingRecordPalette.ink)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(BreedingRecordSurface(cornerRadius: 25))
                .shadow(color: BreedingRecordPalette.shadow, radius: 18, x: 0, y: 8)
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
