import SwiftUI

struct RegistrationCompleteSummary {
    let species: String
    let sex: String
    let hatchDate: String
    let feedingInterval: String
}

struct RegistrationCompleteView: View {
    let summary: RegistrationCompleteSummary
    let onCreateCharacter: () -> Void
    let onHome: () -> Void

    private let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    private let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    private let border = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
    private let forest = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                Image("registration_complete_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .accessibilityHidden(true)

                HStack {
                    Text("9:41")
                    Spacer()
                    Image("registration_complete_indicators")
                        .resizable()
                        .frame(width: 68, height: 13)
                        .accessibilityHidden(true)
                }
                .font(.custom("Jua", size: 16, relativeTo: .caption))
                .foregroundStyle(ink)
                .padding(.horizontal, 36)
                .frame(width: geometry.size.width, height: 54)
                .position(x: geometry.size.width / 2, y: 27)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("registration.complete.statusBar")

                completionContent
                    .frame(width: min(342, max(0, geometry.size.width - 48)))
                    .position(x: geometry.size.width / 2, y: 334)

                actions
                    .frame(width: min(342, max(0, geometry.size.width - 48)))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .preferredColorScheme(.light)
    }

    private var completionContent: some View {
        VStack(spacing: 18) {
            Circle()
                .fill(.ultraThinMaterial)
                .overlay {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay(Circle().stroke(.white, lineWidth: 1))
                .overlay(alignment: .top) {
                    Circle()
                        .stroke(.white.opacity(0.9), lineWidth: 1)
                        .padding(1)
                }
                .frame(width: 120, height: 120)
                .shadow(color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(0.08), radius: 16, x: 0, y: 6)
                .accessibilityLabel("캐릭터 자리")
                .accessibilityIdentifier("registration.complete.avatar")

            VStack(spacing: 4) {
                Text("욱이가 꼬리친구가 됐어요")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("registration.complete.title")

                Text("이제 사진으로 캐릭터를 만들어 볼까요?")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(secondary)
                    .accessibilityIdentifier("registration.complete.subtitle")
            }

            summaryCard
        }
    }

    private var summaryCard: some View {
        VStack(spacing: 0) {
            summaryRow("종", value: summary.species, identifier: "species")
            summaryDivider
            summaryRow("성별", value: summary.sex, identifier: "sex")
            summaryDivider
            summaryRow("해칭일", value: summary.hatchDate, identifier: "hatchDate")
            summaryDivider
            summaryRow("급여 주기", value: summary.feedingInterval, identifier: "feedingInterval")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 4)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white, lineWidth: 1)
        }
        .shadow(color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(0.08), radius: 16, x: 0, y: 6)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("registration.complete.summary")
    }

    private var summaryDivider: some View {
        Rectangle()
            .fill(border)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func summaryRow(_ title: String, value: String, identifier: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .foregroundStyle(secondary)
                .accessibilityIdentifier("registration.complete.summary.\(identifier).label")
            Spacer(minLength: 8)
            Text(value)
                .foregroundStyle(ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("registration.complete.summary.\(identifier).value")
        }
        .font(.custom("Jua", size: 13, relativeTo: .body))
        .tracking(-0.1)
        .frame(maxWidth: .infinity, minHeight: 41, alignment: .center)
    }

    private var actions: some View {
        VStack(spacing: 8) {
            Button(action: onCreateCharacter) {
                Text("캐릭터 만들기")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .tracking(-0.2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(forest, in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.14), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 8)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("registration.complete.createCharacter")

            Button(action: onHome) {
                Text("홈으로")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .tracking(-0.2)
                    .foregroundStyle(ink)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(.white.opacity(0.62), in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("registration.complete.home")
        }
    }
}
