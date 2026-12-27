import SwiftUI

struct CreatureWheelView: View {
    let onShowList: () -> Void
    let onShowDetail: () -> Void

    @State private var selectedCreatureID = 1
    @State private var isRegistrationPresented = false
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""

    private let wheelOrder = [5, 6, 2, 1, 3, 4, 7]
    private let slots = [
        CreatureWheelSlot(x: 295.12, y: 118.06, opacity: 0.55),
        CreatureWheelSlot(x: 237.27, y: 185.11, opacity: 0.75),
        CreatureWheelSlot(x: 199.23, y: 265.09, opacity: 1),
        CreatureWheelSlot(x: 106, y: 349, opacity: 1),
        CreatureWheelSlot(x: 196.58, y: 440.6, opacity: 1),
        CreatureWheelSlot(x: 231.98, y: 520.17, opacity: 0.75),
        CreatureWheelSlot(x: 287.22, y: 585.49, opacity: 0.55)
    ]

    private var selectedCreature: CreatureWheelCreature {
        CreatureWheelCreature.samples.first(where: { $0.id == selectedCreatureID }) ?? CreatureWheelCreature.samples[0]
    }

    private var displayedSlots: [CreatureWheelDisplayedSlot] {
        let selectedIndex = wheelOrder.firstIndex(of: selectedCreatureID) ?? 3
        let shift = selectedIndex - 3

        return slots.enumerated().map { index, slot in
            let creatureIndex = (index + shift + wheelOrder.count) % wheelOrder.count
            let creatureID = wheelOrder[creatureIndex]
            let creature = CreatureWheelCreature.samples.first(where: { $0.id == creatureID }) ?? CreatureWheelCreature.samples[0]
            return CreatureWheelDisplayedSlot(
                creature: creature,
                slot: slot,
                isSelected: index == 3
            )
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                Image("creature_wheel_background")
                    .resizable()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .accessibilityHidden(true)

                Image("creature_wheel_arc")
                    .frame(width: 580, height: 580)
                    .padding(.leading, 310)
                    .padding(.top, 82)
                    .accessibilityHidden(true)

                header
                    .padding(.leading, 24)
                    .padding(.top, 62)

                ForEach(displayedSlots) { displayed in
                    CreatureWheelNodeButton(
                        creature: displayed.creature,
                        isSelected: displayed.isSelected,
                        opacity: displayed.slot.opacity,
                        action: { select(displayed.creature) }
                    )
                    .offset(
                        x: displayed.slot.x,
                        y: displayed.slot.y - (displayed.isSelected ? 0 : 3)
                    )
                    .accessibilityIdentifier("creatureWheel.item.\(displayed.creature.id)")
                }

                selectedCard
                    .padding(.leading, 24)
                    .padding(.top, 650)
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
        }
        .ignoresSafeArea()
        .fullScreenCover(isPresented: $isRegistrationPresented) {
            RegistrationView()
        }
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text("내 아이들")
                    .font(.custom("Jua", size: 13, relativeTo: .title3))
                    .tracking(-0.1)
                    .foregroundStyle(Color(creatureWheelHex: 0x2B2A26))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("creatureWheel.title")

                Text("함께하는 친구 7마리")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(creatureWheelHex: 0x736E65))
                    .accessibilityIdentifier("creatureWheel.subtitle")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            viewModeButton

            Button {
                isRegistrationPresented = true
            } label: {
                Image("creature_wheel_plus")
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(creatureWheelHex: 0x2F6B57).opacity(0.94),
                                        Color(creatureWheelHex: 0x2F6B57).opacity(0.64)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.86), lineWidth: 1)
                    }
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .frame(width: 44, height: 44, alignment: .trailing)
            .accessibilityLabel("개체 등록")
            .accessibilityIdentifier("creatureWheel.registration.plus")
        }
        .frame(width: 342, height: 40)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureWheel.header")
    }

    private var viewModeButton: some View {
        Button {
            onShowList()
        } label: {
            HStack(spacing: 0) {
                Text("목록")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(creatureWheelHex: 0x736E65))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)

                Text("휠")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(creatureWheelHex: 0x2B2A26))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.white.opacity(0.94), in: Capsule())
                    .overlay {
                        Capsule().strokeBorder(Color(creatureWheelHex: 0xE6E1D6).opacity(0.9), lineWidth: 1)
                    }
                    .shadow(color: Color(creatureWheelHex: 0x3D2E1F).opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .padding(3)
            .background {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                Capsule().strokeBorder(.white, lineWidth: 1)
            }
            .frame(width: 78, height: 34)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .frame(width: 78, height: 44)
        .accessibilityLabel("목록 보기")
        .accessibilityValue("휠 보기 선택됨")
        .accessibilityIdentifier("creatureWheel.viewMode.list")
    }

    private var selectedCard: some View {
        Button {
            if selectedCreature.id == 1 {
                onShowDetail()
            } else {
                showNotice(title: "개체 상세", message: "선택한 개체 상세 화면은 준비 중이에요.")
            }
        } label: {
            HStack(spacing: 14) {
                Text(selectedCreature.initial)
                    .font(.custom("Jua", size: 14, relativeTo: .headline))
                    .tracking(-0.1)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(Color(creatureWheelHex: 0x2F6B57), in: RoundedRectangle(cornerRadius: 18))
                    .shadow(color: Color(creatureWheelHex: 0x2F6B57).opacity(0.3), radius: 14, x: 0, y: 6)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedCreature.name)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(Color(creatureWheelHex: 0x2B2A26))
                        .accessibilityIdentifier("creatureWheel.selectedCard.name")

                    Text(selectedCreature.summary)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(Color(creatureWheelHex: 0x6B675E))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .accessibilityIdentifier("creatureWheel.selectedCard.summary")
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image("creature_wheel_chevron_right")
                    .frame(width: 16, height: 16)
                    .frame(width: 34, height: 34)
                    .background(Color(creatureWheelHex: 0x2F6B57), in: Circle())
                    .shadow(color: Color(creatureWheelHex: 0x2F6B57).opacity(0.3), radius: 14, x: 0, y: 6)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 18)
            .frame(width: 342, height: 84)
            .background(.white.opacity(0.5), in: RoundedRectangle(cornerRadius: 24))
            .shadow(color: Color(creatureWheelHex: 0x3C3228).opacity(0.1), radius: 36, x: 0, y: 16)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(selectedCreature.name), \(selectedCreature.summary), 상세 보기")
        .accessibilityIdentifier("creatureWheel.selectedCard")
    }

    private func select(_ creature: CreatureWheelCreature) {
        guard creature.id != selectedCreatureID else {
            if creature.id == 1 {
                onShowDetail()
            } else {
                showNotice(title: "개체 상세", message: "선택한 개체 상세 화면은 준비 중이에요.")
            }
            return
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            selectedCreatureID = creature.id
        }
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }
}

private struct CreatureWheelNodeButton: View {
    let creature: CreatureWheelCreature
    let isSelected: Bool
    let opacity: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isSelected {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(creature.name)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .tracking(-0.1)
                            .foregroundStyle(Color(creatureWheelHex: 0x2B2A26))
                        Text(creature.species)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(Color(creatureWheelHex: 0x736E65))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.45), in: Capsule())
                    .shadow(color: Color(creatureWheelHex: 0x3C3228).opacity(0.08), radius: 20, x: 0, y: 8)
                } else {
                    Text(creature.name)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(Color(creatureWheelHex: 0x6B675E))
                        .frame(minWidth: 20, alignment: .trailing)
                }

                Text(creature.initial)
                    .font(.custom("Jua", size: isSelected ? 16 : creature.compactInitialSize, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(isSelected ? .white : Color(creatureWheelHex: creature.compactInitialColor))
                    .frame(width: isSelected ? 60 : 48, height: isSelected ? 44 : 38)
                    .background {
                        Capsule()
                            .fill(
                                isSelected
                                    ? Color(creatureWheelHex: 0x2F6B57).opacity(0.92)
                                    : .white.opacity(0.5)
                            )
                    }
                    .shadow(
                        color: Color(creatureWheelHex: isSelected ? 0x2F6B57 : 0x3C3228)
                            .opacity(isSelected ? 0.35 : 0.1),
                        radius: isSelected ? 20 : 12,
                        x: 0,
                        y: isSelected ? 8 : 4
                    )
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(opacity)
        .accessibilityLabel("\(creature.name) 선택")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct CreatureWheelCreature: Identifiable {
    let id: Int
    let name: String
    let initial: String
    let species: String
    let summary: String
    let compactInitialSize: CGFloat
    let compactInitialColor: UInt

    static let samples = [
        CreatureWheelCreature(id: 1, name: "욱이", initial: "욱", species: "레오파드 게코", summary: "급여 오늘 · 탈피 12일 전 · 52g", compactInitialSize: 16, compactInitialColor: 0x2F6B57),
        CreatureWheelCreature(id: 2, name: "치토", initial: "치", species: "비어디드 드래곤", summary: "급여 D-1 · 체중 12% 감소 · 412g", compactInitialSize: 13, compactInitialColor: 0x2F6B57),
        CreatureWheelCreature(id: 3, name: "레오", initial: "레", species: "크레스티드 게코", summary: "급여 2일 지남 · 38.2g", compactInitialSize: 13, compactInitialColor: 0x2F6B57),
        CreatureWheelCreature(id: 4, name: "세라", initial: "세", species: "볼 파이톤", summary: "급여 D-6 · 1,240g", compactInitialSize: 16, compactInitialColor: 0x2F6B57),
        CreatureWheelCreature(id: 5, name: "토토", initial: "토", species: "육지거북", summary: "휴면 중 · 860g", compactInitialSize: 16, compactInitialColor: 0x8C877D),
        CreatureWheelCreature(id: 6, name: "루비", initial: "루", species: "콘스네이크", summary: "기록 없음", compactInitialSize: 16, compactInitialColor: 0x2F6B57),
        CreatureWheelCreature(id: 7, name: "하루", initial: "하", species: "펫테일 게코", summary: "급여 D-2 · 46.0g", compactInitialSize: 13, compactInitialColor: 0x2F6B57)
    ]
}

private struct CreatureWheelSlot {
    let x: CGFloat
    let y: CGFloat
    let opacity: Double
}

private struct CreatureWheelDisplayedSlot: Identifiable {
    let creature: CreatureWheelCreature
    let slot: CreatureWheelSlot
    let isSelected: Bool

    var id: Int { creature.id }
}

private extension Color {
    init(creatureWheelHex hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
