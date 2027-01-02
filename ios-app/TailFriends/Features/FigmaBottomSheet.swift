import SwiftUI

extension View {
    /// Figma 하단 시트: 초록색 배경막 위에 화면 가장자리까지 닿는 흰 시트를 올린다.
    /// 시스템 시트는 iOS 26부터 가장자리에서 떨어져 떠 있어 쓰지 않는다.
    func figmaBottomSheet<Content: View>(
        isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(FigmaBottomSheet(isPresented: isPresented, sheetContent: content))
    }
}

private struct FigmaBottomSheet<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder let sheetContent: () -> SheetContent
    @State private var dragOffset: CGFloat = 0

    private let shape = UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)

    func body(content: Content) -> some View {
        content
            .accessibilityHidden(isPresented)
            .overlay {
                ZStack(alignment: .bottom) {
                    if isPresented {
                        Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255).opacity(0.2)
                            .ignoresSafeArea()
                            .onTapGesture(perform: dismiss)
                            .accessibilityHidden(true)
                            .transition(.opacity)

                        sheet
                            .offset(y: dragOffset)
                            .transition(.move(edge: .bottom))
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: isPresented)
            }
    }

    private var sheet: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255))
                .frame(width: 32, height: 4)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle().inset(by: -10))
                .gesture(
                    DragGesture()
                        .onChanged { dragOffset = max(0, $0.translation.height) }
                        .onEnded { value in
                            if value.translation.height > 80 { dismiss() } else { withAnimation { dragOffset = 0 } }
                        }
                )
                .accessibilityHidden(true)

            sheetContent()
        }
        .padding(.top, 11)
        .padding(.horizontal, 25)
        .frame(maxWidth: 390)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 1)
        .background {
            shape
                .fill(.white)
                .shadow(color: Color(red: 31 / 255, green: 28 / 255, blue: 26 / 255).opacity(0.05), radius: 12, y: 8)
                .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, dismiss)
        .onDisappear { dragOffset = 0 }
    }

    private func dismiss() {
        isPresented = false
    }
}
