import SwiftUI

struct BreedingParticipantCard: View {
    let participant: BreedingParticipant

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(participant.role)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(BreedingRecordPalette.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("breedingRecord.participant.\(participant.id).role")

            Text(participant.name)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(BreedingRecordPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .frame(minHeight: 19)
                .accessibilityIdentifier("breedingRecord.participant.\(participant.id).name")
        }
        .frame(maxWidth: .infinity, minHeight: 65, alignment: .leading)
        .padding(.horizontal, 17)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .contain)
    }
}

struct BreedingFactsCard: View {
    let rows: [BreedingRecordRow]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                HStack(spacing: 12) {
                    Text(row.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(BreedingRecordPalette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("breedingRecord.row.\(row.id).title")

                    Text(row.value)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(BreedingRecordPalette.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .accessibilityIdentifier("breedingRecord.row.\(row.id).value")
                }
                .frame(minHeight: 47)

                if index < rows.count - 1 {
                    Rectangle()
                        .fill(BreedingRecordPalette.border)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 3)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }
}

struct BreedingCountdownNotice: View {
    var body: some View {
        HStack(spacing: 10) {
            Text(BreedingRecordExamples.hatchCountdown)
                .font(.custom("Jua", size: 11, relativeTo: .caption2))
                .foregroundStyle(BreedingRecordPalette.success)
                .frame(minHeight: 14)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(BreedingRecordPalette.successBackground, in: Capsule())
                .accessibilityIdentifier("breedingRecord.countdown")

            Text(BreedingRecordExamples.hatchHelper)
                .font(.custom("Jua", size: 11, relativeTo: .caption2))
                .foregroundStyle(BreedingRecordPalette.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("breedingRecord.hatchHelper")

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 50)
        .padding(.horizontal, 17)
        .figmaGlass(in: CreatureDetailStyle.card)
        .accessibilityElement(children: .contain)
    }
}
