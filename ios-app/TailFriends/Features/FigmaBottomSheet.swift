import SwiftUI

extension View {
    /// Figma 하단 시트: 초록색 배경막 위에 화면 가장자리까지 닿는 흰 시트를 올린다.
    /// 시스템 시트는 iOS 26부터 가장자리에서 떨어져 떠 있어 쓰지 않는다.
    func figmaBottomSheet<Content: View>(
        isPresented: Binding<Bool>, isGlass: Bool = false, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(FigmaBottomSheet(isPresented: isPresented, isGlass: isGlass, sheetContent: content))
    }
}

private struct FigmaBottomSheet<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    /// 뒤 화면이 흐리게 비치는 시트. 기본은 불투명한 흰 시트다.
    let isGlass: Bool
    @ViewBuilder let sheetContent: () -> SheetContent
    @State private var dragOffset: CGFloat = 0
    @State private var presentationCount = 0

    private let shape = UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)

    func body(content: Content) -> some View {
        content
            .accessibilityHidden(isPresented)
            .onChange(of: isPresented) { _, isOpening in
                if isOpening {
                    dragOffset = 0
                    presentationCount += 1
                }
            }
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
                // 사라지는 중인 배경막이 바로 이어지는 터치를 가로채지 않게 한다.
                .allowsHitTesting(isPresented)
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

            // 닫히는 도중 다시 열어도 이전 입력이 남지 않게 열 때마다 새로 만든다.
            VStack(spacing: 20, content: sheetContent)
                .id(presentationCount)
        }
        .padding(.top, 11)
        .padding(.horizontal, 25)
        .frame(maxWidth: 390)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 1)
        .background {
            if isGlass {
                Color.clear
                    .figmaGlass(in: shape, from: 0.94, to: 0.64)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                shape
                    .fill(.white)
                    .shadow(color: Color(red: 31 / 255, green: 28 / 255, blue: 26 / 255).opacity(0.05), radius: 12, y: 8)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, dismiss)
    }

    private func dismiss() {
        isPresented = false
    }
}

/// Figma 하단 시트 공통 제목 줄.
struct FigmaSheetHeader: View {
    let title: String
    let subtitle: String
    let idPrefix: String
    /// 09-16처럼 줄 높이가 넉넉한 시트.
    var isLoose = false
    let onClose: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: isLoose ? 2 : 0) {
                Text(title)
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: isLoose ? 23 : 22)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("\(idPrefix).title")
                Text(subtitle)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: isLoose ? 16 : 14)
                    .accessibilityIdentifier("\(idPrefix).subtitle")
            }

            Spacer(minLength: 8)

            Button(action: onClose) {
                Image("icon_close_16")
                    .frame(width: 36, height: 36)
                    .figmaGlass(in: Circle(), from: 0.94, to: 0.64, isOnWhite: true)
                    .contentShape(Rectangle().inset(by: -4))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("\(idPrefix).close")
        }
    }
}

/// Figma 공통 초록 버튼.
struct FigmaPrimaryButton: View {
    let title: String
    let identifier: String
    var height: CGFloat = 48
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: height)
                .background {
                    Capsule()
                        .fill(Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255))
                        .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 10, y: 8)
                }
                .contentShape(Capsule())
        }
        .buttonStyle(FigmaButtonStyle())
        .accessibilityIdentifier(identifier)
    }
}

/// `.plain`과 달리 비활성 상태에서 글자를 따로 흐리게 하지 않는다. Figma는 버튼 전체의 투명도만 낮춘다.
struct FigmaButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Figma 선택 바. 기본은 흰 시트 위에 놓는다.
struct FigmaSegmentedControl<Value: Hashable>: View {
    let options: [(value: Value, title: String, identifier: String)]
    @Binding var selection: Value
    var isOnWhite = true
    /// 선택한 칸이 초록색인 선택 바. 줄 높이가 1pt 더 높다.
    var isAccent = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isSelected = option.value == selection

                Button { selection = option.value } label: {
                    Text(option.title)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(
                            !isSelected ? CreatureDetailStyle.tertiary : isAccent ? .white : CreatureDetailStyle.ink
                        )
                        .frame(maxWidth: .infinity, minHeight: isAccent ? 17 : 16)
                        .padding(.vertical, (isSelected ? 9 : 8) + (isAccent ? 1 : 0))
                        .background {
                            if isSelected {
                                Color.clear.figmaSelectedSurface(in: Capsule(), fill: isAccent ? CreatureDetailStyle.green : .white)
                            }
                        }
                        .contentShape(Rectangle().inset(by: -5))
                }
                .buttonStyle(.plain)
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier(option.identifier)
            }
        }
        .padding(4)
        .figmaGlass(in: Capsule(), isOnWhite: isOnWhite)
    }
}

/// Figma 공통 선택 휠. 가운데 값이 선택된 값이고, 위아래로 밀거나 눌러 바꾼다.
struct FigmaWheel<Value: Hashable>: View {
    let identifier: String
    let label: String
    let optionPrefix: String
    @Binding var selection: Value
    let values: [Value]
    var rowHeight: CGFloat = 48
    /// 가운데에서 위아래로 보이는 줄 수.
    var reach = 2
    let title: (Value) -> String

    private var selectedIndex: Int {
        values.firstIndex(of: selection) ?? 0
    }

    var body: some View {
        ZStack {
            Color.clear
                .frame(height: 41)
                .figmaSelectedSurface(in: Capsule())
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                ForEach(-reach...reach, id: \.self) { offset in
                    let index = selectedIndex + offset
                    if values.indices.contains(index) {
                        row(values[index], offset: offset)
                    } else {
                        Color.clear
                            .frame(height: rowHeight)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .frame(height: 275)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 10)
                .onEnded { value in
                    moveSelection(by: Int((-value.translation.height / rowHeight).rounded()))
                }
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
        .accessibilityValue(title(selection))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: moveSelection(by: 1)
            case .decrement: moveSelection(by: -1)
            @unknown default: break
            }
        }
    }

    private func row(_ value: Value, offset: Int) -> some View {
        Button { selection = value } label: {
            Text(title(value))
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .tracking(-0.1)
                .foregroundStyle(offset == 0 ? CreatureDetailStyle.ink : CreatureDetailStyle.secondary)
                .opacity([1, 0.6, 0.35, 0.2][min(abs(offset), 3)])
                .frame(maxWidth: .infinity)
                .frame(height: rowHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title(value))
        .accessibilityValue(value == selection ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(value == selection ? .isSelected : [])
        .accessibilityIdentifier("\(optionPrefix).\(String(describing: value))")
    }

    private func moveSelection(by steps: Int) {
        guard steps != 0 else { return }
        selection = values[min(max(selectedIndex + steps, values.startIndex), values.index(before: values.endIndex))]
    }
}

/// Figma 공통 스위치(40×24). 누르는 영역은 44pt이고 VoiceOver에는 기본 스위치로 읽힌다.
struct FigmaSwitch: View {
    let title: String
    @Binding var isOn: Bool
    let identifier: String
    var isDisabled = false

    var body: some View {
        Group {
            if isDisabled {
                Image(isOn ? "notification_permission_switch_on" : "notification_permission_switch_off")
            } else {
                Button { isOn.toggle() } label: {
                    Image(isOn ? "batch_feeding_confirmation_switch_on" : "notification_permission_switch_off")
                        .contentShape(Rectangle().inset(by: -10))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(width: 40, height: 24)
        .accessibilityRepresentation {
            Toggle(title, isOn: $isOn)
                .disabled(isDisabled)
                .accessibilityIdentifier(identifier)
        }
    }
}
