import SwiftUI

extension View {
    /// Figma의 유리 표면: 배경 흐림, 흰색 그라데이션, 1pt 흰색 테두리.
    /// 그림자는 표면에만 적용해 안쪽 글자와 아이콘에 번지지 않게 한다.
    func figmaGlass<S: InsettableShape>(
        in shape: S,
        from leading: Double = 0.78,
        to trailing: Double = 0.4,
        isElevated: Bool = false,
        isOnWhite: Bool = false
    ) -> some View {
        background {
            // 흰 카드 위에서는 배경 흐림 재질이 회색으로 보여 흰색을 쓴다.
            shape
                .fill(isOnWhite ? AnyShapeStyle(.white) : AnyShapeStyle(.ultraThinMaterial))
                .overlay {
                    shape.fill(
                        LinearGradient(
                            colors: [.white.opacity(leading), .white.opacity(trailing)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
                .overlay { shape.strokeBorder(.white, lineWidth: 1) }
                .shadow(
                    color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(isElevated ? 0.08 : 0),
                    radius: 16,
                    x: 0,
                    y: 12
                )
        }
    }

    /// Figma의 선택된 표면: 흰(또는 강조색) 바탕, 옅은 베이지 테두리, 두 겹 그림자.
    func figmaSelectedSurface<S: InsettableShape>(
        in shape: S, fill: Color = .white, shadowY: CGFloat = 2, shadowBlur: CGFloat = 8, shadowOpacity: Double = 0.1
    ) -> some View {
        let shadow = Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255)
        return background {
            shape
                .fill(fill)
                .overlay {
                    shape.strokeBorder(Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255).opacity(0.9), lineWidth: 1)
                }
                .shadow(color: shadow.opacity(0.06), radius: 1, x: 0, y: 1)
                .shadow(color: shadow.opacity(shadowOpacity), radius: shadowBlur / 2, x: 0, y: shadowY)
        }
    }
}

extension View {
    /// Figma의 안내 카드: 흰색에서 호박색으로 이어지는 유리 표면.
    func figmaAmberGlass(shadowOpacity: Double = 0) -> some View {
        background {
            CreatureDetailStyle.card
                .fill(.ultraThinMaterial)
                .overlay {
                    FigmaDiagonalGradient(stops: [
                        .init(color: .white.opacity(0.88), location: 0),
                        .init(color: CreatureDetailStyle.amber.opacity(0.75), location: 1)
                    ])
                    .clipShape(CreatureDetailStyle.card)
                }
                .overlay { CreatureDetailStyle.card.strokeBorder(.white, lineWidth: 1) }
                .shadow(color: Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(shadowOpacity), radius: 12, y: 8)
        }
    }
}

/// Figma의 대각선 그라데이션. SwiftUI와 달리 같은 색 띠가 반대쪽 대각선과 나란하다.
struct FigmaDiagonalGradient: View {
    let stops: [Gradient.Stop]

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width * geometry.size.width
            let height = geometry.size.height * geometry.size.height
            let ratio = width / max(1, width + height)

            LinearGradient(
                stops: stops,
                startPoint: UnitPoint(x: ratio - 0.5, y: 0.5 - ratio),
                endPoint: UnitPoint(x: 1.5 - ratio, y: 0.5 + ratio)
            )
        }
        .accessibilityHidden(true)
    }
}

/// Figma 공통 뒤로(또는 닫기) 버튼(지름 36). 누르는 영역은 44pt다.
struct FigmaBackButton: View {
    let identifier: String
    var isClose = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(isClose ? "icon_close_16" : "health_care_temperature_humidity_back")
                .frame(width: 36, height: 36)
                .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
                .contentShape(Rectangle().inset(by: -4))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isClose ? "닫기" : "뒤로")
        .accessibilityIdentifier(identifier)
    }
}

/// Figma 공통 배경(기본 390×844). 자산 카탈로그는 SVG 흐림 필터를 그리지 않아 직접 그린다.
struct FigmaBackground: View {
    /// 베이지색 원의 세로 중심. 화면마다 달라 Figma 값을 넘긴다.
    var warmY: CGFloat = 500
    var showsGreen = true
    /// 스크롤 화면은 Figma 프레임 전체 높이를 넘긴다.
    var figmaHeight: CGFloat = 844

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if showsGreen {
                    blob(Color(red: 228 / 255, green: 238 / 255, blue: 223 / 255).opacity(0.65), width: 322, height: 322, x: 41, y: 581)
                }
                blob(Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255).opacity(0.35), width: 240, height: 240, x: 320, y: warmY)
                blob(.white.opacity(0.75), width: 300, height: 220, x: 70, y: 50, blur: 50)
            }
            .frame(width: 390, height: figmaHeight)
            .scaleEffect(x: geometry.size.width / 390, y: geometry.size.height / figmaHeight, anchor: .topLeading)
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
        }
        .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255))
        .clipped()
        .accessibilityHidden(true)
    }

    private func blob(
        _ color: Color, width: CGFloat, height: CGFloat, x: CGFloat, y: CGFloat, blur: CGFloat = 55
    ) -> some View {
        Ellipse()
            .fill(color)
            .frame(width: width, height: height)
            .blur(radius: blur)
            .position(x: x, y: y)
    }
}
