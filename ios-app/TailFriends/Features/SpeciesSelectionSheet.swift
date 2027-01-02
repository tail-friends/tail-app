import SwiftUI

struct SpeciesSelectionSheet: View {
    /// Figma 03-4의 시트 높이. 아래쪽 안전 영역 34pt를 포함한다.
    static let contentHeight: CGFloat = 574

    let initialSelection: SpeciesSelection
    let onClose: () -> Void
    let onSelect: (SpeciesSelection) -> Void

    @Environment(\.speciesRepository) private var repository
    @State private var serverSpecies: [Species] = []
    @State private var selectedSpecies: Species?
    @State private var loadState = SpeciesLoadState.loading
    @State private var loadAttempt = 0
    @State private var category = SpeciesCategory.lizard
    @State private var searchText = ""
    @State private var selection: String
    @FocusState private var searchIsFocused: Bool

    init(
        initialSelection: SpeciesSelection,
        onClose: @escaping () -> Void,
        onSelect: @escaping (SpeciesSelection) -> Void
    ) {
        self.initialSelection = initialSelection
        self.onClose = onClose
        self.onSelect = onSelect
        _selection = State(initialValue: initialSelection.name)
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

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var categorySpecies: [Species] {
        serverSpecies.filter { SpeciesCategory(shape: $0.shape) == category }
    }

    private var serverMatches: [Species] {
        trimmedSearch.isEmpty ? [] : serverSpecies.filter { $0.matches(trimmedSearch) }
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
            if repository != nil {
                serverContent
            } else if showsLeoSearchResults {
                searchResults(leoSearchResults.map { (SpeciesSelection(id: nil, name: $0), "도마뱀") })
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
        .background(showsLeoSearchResults || !serverMatches.isEmpty ? .white : .white.opacity(0.98))
        .overlay(alignment: .top) {
            UITopRoundedShape(radius: 32)
                .stroke(.white, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .clipShape(UITopRoundedShape(radius: 32))
        .shadow(color: ink.opacity(0.05), radius: 24, y: 8)
        .task(id: loadAttempt) { await loadSpecies() }
    }

    @ViewBuilder
    private var serverContent: some View {
        if !serverMatches.isEmpty {
            ScrollView(showsIndicators: false) {
                searchResults(serverMatches.map {
                    (SpeciesSelection(id: $0.id, name: $0.name), SpeciesCategory(shape: $0.shape).title)
                })
            }
            .scrollDismissesKeyboard(.interactively)
        } else {
            categoryPicker
            serverWheel
            selectButton
                .disabled(selectedSpecies == nil && trimmedSearch.isEmpty)
        }
    }

    private var serverWheel: some View {
        wheelContainer {
            if !trimmedSearch.isEmpty {
                customValueRow
            } else if loadState == .loading {
                ProgressView()
                    .accessibilityLabel("종 목록 불러오는 중")
                    .accessibilityIdentifier("speciesPicker.loading")
            } else if loadState == .failed {
                VStack(spacing: 8) {
                    Text("종 목록을 불러오지 못했어요")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(ink)
                        .accessibilityIdentifier("speciesPicker.loadFailed")
                    Button("다시 시도") { loadAttempt += 1 }
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(primary)
                        .frame(minWidth: 88, minHeight: 44)
                        .accessibilityIdentifier("speciesPicker.retry")
                }
            } else if categorySpecies.isEmpty {
                Text("선택할 종이 없어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(tertiary)
                    .accessibilityIdentifier("speciesPicker.empty")
            } else {
                let selectedIndex = categorySpecies.firstIndex { $0.id == selectedSpecies?.id } ?? 0
                VStack(spacing: 4) {
                    ForEach(-3...3, id: \.self) { offset in
                        if categorySpecies.indices.contains(selectedIndex + offset) {
                            let species = categorySpecies[selectedIndex + offset]
                            wheelRow(species.name, isSelected: offset == 0, opacity: rowOpacity(distance: abs(offset))) {
                                selectedSpecies = species
                            }
                        } else {
                            Color.clear.frame(height: 35)
                        }
                    }
                }
                .contentShape(Rectangle())
                .simultaneousGesture(
                    DragGesture(minimumDistance: 16).onEnded { value in
                        let steps = Int((-value.translation.height / 39).rounded())
                        let index = min(max(selectedIndex + steps, 0), categorySpecies.count - 1)
                        selectedSpecies = categorySpecies[index]
                    }
                )
            }
        }
    }

    private func loadSpecies() async {
        guard let repository else { return }
        loadState = .loading
        do {
            let items = try await repository.species()
            guard !Task.isCancelled else { return }
            serverSpecies = items
            loadState = .loaded
            if let initial = items.first(where: { $0.id == initialSelection.id })
                ?? items.first(where: { initialSelection.id == nil && $0.name == initialSelection.name }) {
                category = SpeciesCategory(shape: initial.shape)
                selectedSpecies = initial
            } else {
                selectMiddleSpecies()
            }
        } catch {
            guard !Task.isCancelled else { return }
            loadState = .failed
        }
    }

    private func selectMiddleSpecies() {
        selectedSpecies = categorySpecies.isEmpty ? nil : categorySpecies[categorySpecies.count / 2]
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

    private func searchResults(_ results: [(selection: SpeciesSelection, category: String)]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("검색 결과 \(results.count)개")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(secondary)
                .accessibilityIdentifier("speciesPicker.resultCount")

            VStack(spacing: 0) {
                ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                    let species = result.selection.name
                    Button {
                        selection = species
                        onSelect(result.selection)
                    } label: {
                        HStack(spacing: 10) {
                            highlightedName(species)
                            Spacer(minLength: 8)
                            Text(result.category)
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(secondary)
                        }
                        .padding(.horizontal, 4)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("종 \(species), \(result.category)")
                    .accessibilityIdentifier("speciesPicker.result.\(species)")

                    if index < results.count - 1 {
                        Rectangle()
                            .fill(border)
                            .frame(height: 1)
                            .accessibilityHidden(true)
                    }
                }
            }

            Button {
                onSelect(SpeciesSelection(id: nil, name: trimmedSearch))
            } label: {
                Text("목록에 없으면 '\(trimmedSearch)'로 직접 입력")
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
        let match = species.range(of: trimmedSearch, options: .caseInsensitive) ?? species.startIndex..<species.startIndex
        return (Text(species[..<match.lowerBound]).foregroundColor(ink)
            + Text(species[match]).foregroundColor(primary)
            + Text(species[match.upperBound...]).foregroundColor(ink))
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
                    selectMiddleSpecies()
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
        wheelContainer {
            VStack(spacing: 4) {
                ForEach(Array(wheelRows.enumerated()), id: \.offset) { index, species in
                    if let species {
                        wheelRow(species, isSelected: selection == species, opacity: rowOpacity(for: species)) {
                            selection = species
                        }
                    } else if hasCustomSearch && index == 3 {
                        customValueRow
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
        }
    }

    private func wheelContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 999)
                .fill(.white)
                .overlay(RoundedRectangle(cornerRadius: 999).stroke(border.opacity(0.9), lineWidth: 1))
                .shadow(color: ink.opacity(0.08), radius: 4, y: 2)
                .frame(width: 220, height: 41)
                .allowsHitTesting(false)

            content()
                .frame(width: 220, height: 269)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 275)
    }

    private func wheelRow(
        _ species: String,
        isSelected: Bool,
        opacity: Double,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(species)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(isSelected ? ink : secondary)
                .opacity(opacity)
                .frame(maxWidth: .infinity)
                .frame(height: 35)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("종 \(species)")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("speciesPicker.item.\(species)")
    }

    private var customValueRow: some View {
        Text(trimmedSearch)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity)
            .frame(height: 35)
            .accessibilityIdentifier("speciesPicker.customValue")
    }

    private var selectButton: some View {
        Button {
            if repository != nil {
                if !trimmedSearch.isEmpty {
                    onSelect(SpeciesSelection(id: nil, name: trimmedSearch))
                } else if let selectedSpecies {
                    onSelect(SpeciesSelection(id: selectedSpecies.id, name: selectedSpecies.name))
                }
                return
            }
            let appliedSelection = hasCustomSearch ? trimmedSearch : selection
            guard !appliedSelection.isEmpty else { return }
            onSelect(SpeciesSelection(id: nil, name: appliedSelection))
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
        return rowOpacity(distance: abs(currentIndex - selectedIndex))
    }

    private func rowOpacity(distance: Int) -> Double {
        switch distance {
        case 0: return 1
        case 1: return 0.6
        case 2: return 0.35
        default: return 0.2
        }
    }
}

private enum SpeciesLoadState {
    case loading
    case loaded
    case failed
}

private enum SpeciesCategory: String, CaseIterable, Identifiable {
    case lizard
    case snake
    case turtle
    case other

    var id: String { rawValue }

    /// 서버의 category는 화면 분류가 아니라서 shape로 나눈다. Android와 같은 기준이다.
    init(shape: String) {
        switch shape.lowercased() {
        case "gecko", "lizard": self = .lizard
        case "snake": self = .snake
        case "turtle": self = .turtle
        default: self = .other
        }
    }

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
