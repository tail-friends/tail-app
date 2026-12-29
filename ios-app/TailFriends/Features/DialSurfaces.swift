import SwiftUI

/// 다이얼의 유리판과 중심 원. 반투명 면 아래로 그림자가 비치지 않게 바깥쪽만 남긴다.
struct DialDisc: View {
    enum Style { case glass, core }

    let style: Style
    let diameter: CGFloat

    var body: some View {
        let isGlass = style == .glass

        ZStack {
            Circle()
                .fill(Color(red: 60 / 255, green: 50 / 255, blue: 40 / 255).opacity(isGlass ? 0.1 : 0.12))
                .padding(isGlass ? 4 : 2)
                .blur(radius: isGlass ? 24 : 15)
                .offset(y: isGlass ? 24 : 14)
                .mask {
                    Rectangle()
                        .padding(-100)
                        .overlay { Circle().blendMode(.destinationOut) }
                        .compositingGroup()
                }
            Circle().fill(.white.opacity(isGlass ? 0.28 : 0.55))
            Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}
