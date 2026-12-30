import SwiftUI

struct BreedingParticipantCard: View {
    let participant: BreedingParticipant

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(participant.role)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(BreedingRecordPalette.tertiary)
                .accessibilityIdentifier("breedingRecord.participant.\(participant.id).role")

            Text(participant.name)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(BreedingRecordPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .accessibilityIdentifier("breedingRecord.participant.\(participant.id).name")
        }
        .frame(maxWidth: .infinity, minHeight: 65, alignment: .leading)
        .padding(.horizontal, 16)
        .background(BreedingRecordSurface(cornerRadius: 12))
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
                .frame(minHeight: 48)

                if index < rows.count - 1 {
                    Rectangle()
                        .fill(BreedingRecordPalette.border.opacity(0.75))
                        .frame(height: 0.5)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
        .background(BreedingRecordSurface(cornerRadius: 22))
        .shadow(color: BreedingRecordPalette.shadow, radius: 18, x: 0, y: 8)
    }
}

struct BreedingCountdownNotice: View {
    var body: some View {
        HStack(spacing: 10) {
            Text(BreedingRecordExamples.hatchCountdown)
                .font(.custom("Jua", size: 10, relativeTo: .caption2))
                .foregroundStyle(BreedingRecordPalette.forest)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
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
        .padding(.horizontal, 16)
        .background(BreedingRecordSurface(cornerRadius: 22))
        .accessibilityElement(children: .contain)
    }
}

struct BreedingRecordSurface: View {
    let cornerRadius: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(LinearGradient(
                        colors: [.white.opacity(0.78), .white.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.94), lineWidth: 1)
            }
    }
}
