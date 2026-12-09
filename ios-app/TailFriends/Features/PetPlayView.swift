import SwiftUI

struct PetPlayView: View {
    private let onBack: () -> Void

    @State private var foods = PetPlayFood.figmaSample
    @State private var lastTap = PetPlayFood.tapSample
    @State private var showsRecordNotice = false

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            ZStack(alignment: .top) {
                PetPlayPalette.habitat.ignoresSafeArea()
                    .overlay {
                        Rectangle()
                            .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                            .ignoresSafeArea()
                            .accessibilityHidden(true)
                    }

                playfield(size: size)
                foodArtwork(size: size)

                habitatPlaceholder(size: size)
                speechBubble(size: size)
                heart(size: size)

                header
                    .padding(.horizontal, 24)
                    .padding(.top, 11)

                footer
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                if showsRecordNotice {
                    Text("급여 기록 기능은 아직 연결되지 않았어요.")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(PetPlayPalette.ink)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay {
                            Capsule()
                                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                        }
                        .shadow(color: PetPlayPalette.shadow.opacity(0.08), radius: 16, x: 0, y: 12)
                        .padding(.bottom, 92)
                        .accessibilityIdentifier("petPlay.recordNotice")
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: showsRecordNotice)
            .task(id: showsRecordNotice) {
                guard showsRecordNotice else { return }
                try? await Task.sleep(for: .seconds(3))
                guard !Task.isCancelled else { return }
                showsRecordNotice = false
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(spacing: 0) {
            Button(action: onBack) {
                Image("pet_play_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                        .background {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .overlay {
                                    Circle().fill(PetPlayPalette.glassGradient)
                                }
                    }
                    .overlay {
                        Circle().strokeBorder(.white, lineWidth: 1)
                    }
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로")
            .accessibilityIdentifier("petPlay.back")

            Spacer(minLength: 0)
            Color.clear
                .frame(width: 36, height: 36)
                .accessibilityHidden(true)
        }
        .overlay {
            Text("바닥을 누르면 먹이가 떨어져요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(PetPlayPalette.secondary)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule().fill(PetPlayPalette.glassGradient)
                        }
                }
                .overlay {
                    Capsule().strokeBorder(.white, lineWidth: 1)
                }
                .accessibilityIdentifier("petPlay.instruction")
        }
        .frame(height: 36)
    }

    private func playfield(size: CGSize) -> some View {
        GeometryReader { board in
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    SpatialTapGesture(coordinateSpace: .local)
                        .onEnded { value in
                            addVirtualFood(at: value.location, boardSize: board.size, canvasSize: size)
                        }
                )
            .accessibilityLabel("사육장 바닥")
            .accessibilityHint("눌러서 화면 속 가상 먹이를 떨어뜨려요.")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction {
                    addVirtualFood(
                        at: CGPoint(x: board.size.width / 2, y: board.size.height / 2),
                        boardSize: board.size,
                        canvasSize: size
                    )
                }
            .accessibilityIdentifier("petPlay.playfield")
                .frame(width: board.size.width, height: board.size.height)
        }
        .frame(height: size.height * 0.7)
        .offset(y: size.height * 0.15)
    }

    private func addVirtualFood(at location: CGPoint, boardSize: CGSize, canvasSize: CGSize) {
        let food = PetPlayFood(
            id: foods.count,
            x: min(max(0.08, location.x / boardSize.width), 0.92),
            y: min(max(0.18, (canvasSize.height * 0.15 + location.y) / canvasSize.height), 0.85)
        )
        withAnimation(.spring(duration: 0.32, bounce: 0.18)) {
            foods.append(food)
            lastTap = food
        }
    }

    private func foodArtwork(size: CGSize) -> some View {
        ZStack {
            ForEach(foods) { food in
                Image("pet_play_cricket")
                    .resizable()
                    .frame(width: 16, height: 10)
                    .position(x: size.width * food.x, y: size.height * food.y)
                    .accessibilityHidden(true)
                    .accessibilityIdentifier("petPlay.cricket")
            }

            Image("pet_play_tap")
                .resizable()
                .frame(width: 44, height: 44)
                .position(x: size.width * lastTap.x, y: size.height * lastTap.y)
                .accessibilityHidden(true)
        }
        .allowsHitTesting(false)
    }

    private func habitatPlaceholder(size: CGSize) -> some View {
        Image("pet_play_placeholder")
            .resizable()
            .frame(width: 28, height: 24)
            .position(x: size.width * 0.5, y: size.height * 0.462)
            .accessibilityLabel("사육장 사진 자리")
            .accessibilityIdentifier("petPlay.placeholder")
    }

    private func speechBubble(size: CGSize) -> some View {
        Text("군먹!")
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(PetPlayPalette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay {
                                    Capsule().fill(PetPlayPalette.glassGradient)
                                }
                        }
            .overlay {
                Capsule().strokeBorder(.white, lineWidth: 1)
            }
            .shadow(color: PetPlayPalette.shadow.opacity(0.08), radius: 16, x: 0, y: 12)
            .position(x: size.width * (224.5 / 390), y: size.height * 0.429)
            .accessibilityIdentifier("petPlay.speechBubble")
    }

    private func heart(size: CGSize) -> some View {
        Image("pet_play_heart")
            .resizable()
            .frame(width: 22, height: 20)
            .position(x: size.width * (273 / 390), y: size.height * 0.437)
            .accessibilityHidden(true)
    }

    private var footer: some View {
        VStack(spacing: 20) {
            HStack(spacing: 10) {
                Text("\(foods.count)마리 먹었어요")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityIdentifier("petPlay.foodCount")

                Button {
                    showsRecordNotice = true
                } label: {
                    Text("급여 기록하기")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(PetPlayPalette.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.white, in: Capsule())
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("petPlay.record")
            }
            .padding(.leading, 18)
            .padding(.trailing, 8)
            .frame(height: 48)
            .background(PetPlayPalette.primary, in: Capsule())
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("petPlay.footerActions")

            Text("화면 속 급여는 실제 기록에 자동 저장되지 않아요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(PetPlayPalette.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                .accessibilityIdentifier("petPlay.disclaimer")
        }
        .frame(maxWidth: .infinity)
    }
}

private struct PetPlayFood: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat

    static let figmaSample = [
        PetPlayFood(id: 0, x: 128.0 / 390, y: 506.0 / 785),
        PetPlayFood(id: 1, x: 258.0 / 390, y: 556.0 / 785),
        PetPlayFood(id: 2, x: 98.0 / 390, y: 596.0 / 785)
    ]

    static let tapSample = PetPlayFood(id: 1, x: 250.0 / 390, y: 551.0 / 785)
}

private enum PetPlayPalette {
    static let glassGradient = LinearGradient(
        colors: [.white.opacity(0.94), .white.opacity(0.64)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let habitat = Color(red: 228.0 / 255, green: 221.0 / 255, blue: 211.0 / 255)
    static let primary = Color(red: 47.0 / 255, green: 107.0 / 255, blue: 87.0 / 255)
    static let ink = Color(red: 43.0 / 255, green: 42.0 / 255, blue: 38.0 / 255)
    static let secondary = Color(red: 107.0 / 255, green: 103.0 / 255, blue: 94.0 / 255)
    static let shadow = Color(red: 61.0 / 255, green: 51.0 / 255, blue: 41.0 / 255)
}

struct PetPlayPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                PetPlayView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("12-2 · 펫과 놀기")
                        .font(.custom("Jua", size: 18, relativeTo: .headline))
                        .foregroundStyle(PetPlayPalette.ink)
                        .accessibilityIdentifier("petPlay.preview.disclosure")

                    Text("먹이와 먹은 수는 화면 미리보기예요. 실제 급여나 기록으로 저장되지 않아요.")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(PetPlayPalette.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .accessibilityIdentifier("petPlay.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(PetPlayPalette.habitat.ignoresSafeArea())
            }
        }
        .preferredColorScheme(.light)
    }
}
