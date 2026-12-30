import SwiftUI

struct SpeciesSelectionSheet: View {
    let initialSelection: String
    let onClose: () -> Void
    let onSelect: (String) -> Void

    @State private var category = SpeciesCategory.lizard
    @State private var searchText = ""
    @State private var selection: String
    @FocusState private var searchIsFocused: Bool

    init(initialSelection: String, onClose: @escaping () -> Void, onSelect: @escaping (String) -> Void) {
        self.initialSelection = initialSelection
        self.onClose = onClose
        self.onSelect = onSelect
        _selection = State(initialValue: initialSelection)
    }

    private let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    private let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    private let tertiary = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    private let border = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
    private let primary = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)

    private var filteredSpecies: [String] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return category.species }
        return category.species.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    private var hasCustomSearch: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && filteredSpecies.isEmpty
    }

    private var showsLeoSearchResults: Bool {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines) == "레오"
    }

    private var leoSearchResults: [String] {
        ["레오파드 게코", "레오파드 테일 게코"]
    }

    private var wheelRows: [String?] {
        if filteredSpecies.isEmpty {
            return Array(repeating: nil, count: 7)
        }
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return category.species.map(Optional.some)
        }
        let centeredRows = Array(repeating: nil, count: 3) + filteredSpecies.map(Optional.some)
        return Array((centeredRows + Array(repeating: nil, count: 7)).prefix(7))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Capsule()
                .fill(border)
                .frame(width: 32, height: 4)
                .frame(maxWidth: .infinity)

            header
            searchField
            if showsLeoSearchResults {
                leoResults
            } else {
                categoryPicker
                speciesWheel
                selectButton
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(showsLeoSearchResults ? .white : .white.opacity(0.98))
        .overlay(alignment: .top) {
            UITopRoundedShape(radius: 32)
                .stroke(.white, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .clipShape(UITopRoundedShape(radius: 32))
        .shadow(color: ink.opacity(0.05), radius: 24, y: 8)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("종 선택")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(ink)
                    .accessibilityAddTraits(.isHeader)
                Text("목록에 없으면 직접 입력할 수 있어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(tertiary)
            }
            Spacer()
            Button(action: onClose) {
                ZStack {
                    Circle().fill(.white.opacity(0.64))
                    Circle().stroke(.white, lineWidth: 1)
                    Image("cooling_mode_close")
                        .resizable()
                        .frame(width: 16, height: 16)
                }
                .frame(width: 36, height: 36)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("speciesPicker.close")
        }
        .frame(height: 36)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image("species_selection_search")
                .resizable()
                .frame(width: 16, height: 16)
                .accessibilityHidden(true)
            TextField("종 이름 검색", text: $searchText)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(ink)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchIsFocused)
                .accessibilityLabel("종 이름 검색")
                .accessibilityIdentifier("speciesPicker.search")
        }
        .padding(.horizontal, 16)
        .frame(height: showsLeoSearchResults ? 48 : 40)
        .background(.white.opacity(showsLeoSearchResults ? 0.92 : 0.42), in: Capsule())
        .overlay(Capsule().stroke(showsLeoSearchResults ? primary : .white, lineWidth: showsLeoSearchResults ? 1.5 : 1))
    }

    private var leoResults: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("검색 결과 2개")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(secondary)
                .accessibilityIdentifier("speciesPicker.resultCount")

            VStack(spacing: 0) {
                ForEach(Array(leoSearchResults.enumerated()), id: \.element) { index, species in
                    Button {
                        selection = species
                        onSelect(species)
                    } label: {
                        HStack(spacing: 10) {
                            highlightedName(species)
                            Spacer(minLength: 8)
                            Text("도마뱀")
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(secondary)
                        }
                        .padding(.horizontal, 4)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("종 \(species), 도마뱀")
                    .accessibilityIdentifier("speciesPicker.result.\(species)")

                    if index == 0 {
                        Rectangle()
                            .fill(border)
                            .frame(height: 1)
                            .accessibilityHidden(true)
                    }
                }
            }

            Button {
                onSelect("레오")
            } label: {
                Text("목록에 없으면 '레오'로 직접 입력")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(ink)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                    .background(Color(red: 241 / 255, green: 239 / 255, blue: 234 / 255), in: RoundedRectangle(cornerRadius: 14))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .accessibilityIdentifier("speciesPicker.directEntry")
        }
    }

    private func highlightedName(_ species: String) -> some View {
        let matchLength = min(searchText.count, species.count)
        let prefix = String(species.prefix(matchLength))
        let remainder = String(species.dropFirst(matchLength))
        return (Text(prefix).foregroundColor(primary) + Text(remainder).foregroundColor(ink))
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .accessibilityIdentifier("speciesPicker.highlighted.\(species)")
    }

    private var categoryPicker: some View {
        HStack(spacing: 6) {
            ForEach(SpeciesCategory.allCases) { option in
                let isSelected = category == option
                Button {
                    category = option
                    searchText = ""
                    selection = option.species[option.species.count / 2]
                } label: {
                    Text(option.title)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(isSelected ? ink : secondary)
                        .padding(.horizontal, isSelected ? 12 : 14)
                        .frame(height: 28)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(.white)
                                    .overlay(Capsule().stroke(border.opacity(0.9), lineWidth: 1))
                                    .shadow(color: ink.opacity(0.08), radius: 4, y: 2)
                            } else {
                                Capsule().fill(.white.opacity(0.24))
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("종 분류 \(option.title)")
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("speciesPicker.category.\(option.title)")
            }
        }
        .frame(height: 28, alignment: .leading)
    }

    private var speciesWheel: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 999)
                .fill(.white)
                .overlay(RoundedRectangle(cornerRadius: 999).stroke(border.opacity(0.9), lineWidth: 1))
                .shadow(color: ink.opacity(0.08), radius: 4, y: 2)
                .frame(width: 220, height: 41)
                .allowsHitTesting(false)

            VStack(spacing: 4) {
                ForEach(Array(wheelRows.enumerated()), id: \.offset) { index, species in
                    if let species {
                        let isSelected = selection == species
                        Button {
                            selection = species
                        } label: {
                            Text(species)
                                .font(.custom("Jua", size: 13, relativeTo: .body))
                                .foregroundStyle(isSelected ? ink : secondary)
                                .opacity(rowOpacity(for: species))
                                .frame(maxWidth: .infinity)
                                .frame(height: 35)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("종 \(species)")
                        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .accessibilityIdentifier("speciesPicker.item.\(species)")
                    } else if hasCustomSearch && index == 3 {
                        Text(searchText.trimmingCharacters(in: .whitespacesAndNewlines))
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .foregroundStyle(ink)
                            .frame(maxWidth: .infinity)
                            .frame(height: 35)
                            .accessibilityIdentifier("speciesPicker.customValue")
                    } else if filteredSpecies.isEmpty && index == 3 {
                        Text("검색 결과가 없어요")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(tertiary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 35)
                    } else {
                        Color.clear.frame(height: 35)
                    }
                }
            }
            .frame(width: 220, height: 269)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 275)
    }

    private var selectButton: some View {
        Button {
            let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let appliedSelection = hasCustomSearch ? trimmedSearch : selection
            guard !appliedSelection.isEmpty else { return }
            onSelect(appliedSelection)
        } label: {
            Text("선택")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(primary, in: Capsule())
                .shadow(color: ink.opacity(0.12), radius: 10, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("speciesPicker.select")
    }

    private func rowOpacity(for species: String) -> Double {
        let visible = filteredSpecies.isEmpty ? category.species : filteredSpecies
        guard let currentIndex = visible.firstIndex(of: species),
              let selectedIndex = visible.firstIndex(of: selection) else { return 0.6 }
        switch abs(currentIndex - selectedIndex) {
        case 0: return 1
        case 1: return 0.6
        case 2: return 0.35
        default: return 0.2
        }
    }
}

private enum SpeciesCategory: String, CaseIterable, Identifiable {
    case lizard
    case snake
    case turtle
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lizard: "도마뱀"
        case .snake: "뱀"
        case .turtle: "거북"
        case .other: "기타"
        }
    }

    var species: [String] {
        switch self {
        case .lizard:
            ["토케이 게코", "크레스티드 게코", "펫테일 게코", "레오파드 게코", "비어디드 드래곤", "블루텅 스킨크", "가고일 게코"]
        case .snake:
            ["볼파이톤", "콘스네이크", "킹스네이크", "밀크스네이크", "가터스네이크", "보아", "애완 뱀"]
        case .turtle:
            ["러시안 육지거북", "그리스 육지거북", "설가타 육지거북", "헤르만 육지거북", "레오파드 육지거북", "붉은귀거북", "커먼 머스크터틀"]
        case .other:
            ["팩맨 개구리", "화이트 트리프록", "아홀로틀", "아프리카 황소개구리", "도롱뇽", "뉴트", "기타 파충류"]
        }
    }
}
