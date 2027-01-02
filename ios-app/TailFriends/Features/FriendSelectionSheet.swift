import SwiftUI

struct FriendSelectionFriend: Identifiable, Equatable {
    static let idWithLocalRecordSamples = "yukyi"

    let id: String
    let name: String
    let species: String
    let initial: String
    let avatarTone: FriendAvatarTone

    static let samples = [
        FriendSelectionFriend(id: idWithLocalRecordSamples, name: "욱이", species: "레오파드 게코", initial: "욱", avatarTone: .forest),
        FriendSelectionFriend(id: "chito", name: "치토", species: "비어디드 드래곤", initial: "치", avatarTone: .forest),
        FriendSelectionFriend(id: "leo", name: "레오", species: "크레스티드 게코", initial: "레", avatarTone: .forest),
        FriendSelectionFriend(id: "sera", name: "세라", species: "볼 파이톤", initial: "세", avatarTone: .forest),
        FriendSelectionFriend(id: "toto", name: "토토", species: "육지거북", initial: "토", avatarTone: .sand),
        FriendSelectionFriend(id: "ruby", name: "루비", species: "콘스네이크", initial: "루", avatarTone: .forest),
        FriendSelectionFriend(id: "haru", name: "하루", species: "펫테일 게코", initial: "하", avatarTone: .forest)
    ]
}

enum FriendAvatarTone: Equatable {
    case forest
    case sand
}

enum FriendSelectionState: Equatable {
    case all
    case none
    case friend(String)

    func isSelected(friendID: String) -> Bool {
        switch self {
        case .all:
            return true
        case .none:
            return false
        case .friend(let selectedID):
            return selectedID == friendID
        }
    }
}

/// `figmaBottomSheet` 안에 놓는 친구 선택 내용(Figma 08-3).
struct FriendSelectionSheet: View {
    @Binding var selectionState: FriendSelectionState
    let onClose: () -> Void

    var body: some View {
        header

        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                allFriendsRow
                ForEach(FriendSelectionFriend.samples, content: friendRow)
            }
            .padding(1)
        }
        // Figma처럼 여섯 줄이 보이고 나머지는 밀어서 본다.
        .frame(maxHeight: 352)
        .padding(.bottom, 1)
        .accessibilityIdentifier("friendSelection.scroll")
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("친구 선택")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 22)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("friendSelection.title")

                Text("기록을 볼 친구를 골라 주세요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("friendSelection.subtitle")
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
            .accessibilityIdentifier("friendSelection.close")
        }
    }

    private var allFriendsRow: some View {
        Button {
            selectionState = selectionState == .all ? .none : .all
        } label: {
            HStack(spacing: 12) {
                rowText("전체 친구", detail: "7마리")
                Spacer(minLength: 0)
                radio(isSelected: selectionState == .all)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("전체 친구, 7마리")
        .accessibilityValue(selectionState == .all ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(selectionState == .all ? .isSelected : [])
        .accessibilityIdentifier("friendSelection.all")
    }

    private func friendRow(_ friend: FriendSelectionFriend) -> some View {
        let isSelected = selectionState.isSelected(friendID: friend.id)

        return Button {
            selectionState = .friend(friend.id)
        } label: {
            HStack(spacing: 12) {
                Text(friend.initial)
                    .font(.custom("Jua", size: 10, relativeTo: .caption2))
                    .tracking(-0.1)
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(
                        friend.avatarTone == .sand
                            ? CreatureDetailStyle.tertiary
                            : Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                    .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(.white, lineWidth: 1) }

                rowText(friend.name, detail: friend.species)
                Spacer(minLength: 0)
                radio(isSelected: isSelected)
            }
            .padding(.horizontal, isSelected ? 15 : 14)
            .padding(.top, 12)
            .padding(.bottom, isSelected ? 12 : 11)
            .background {
                if isSelected {
                    Color.clear.figmaSelectedSurface(in: CreatureDetailStyle.card)
                } else {
                    VStack(spacing: 0) {
                        CreatureDetailStyle.line.frame(height: 1)
                        Spacer(minLength: 0)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(friend.name), \(friend.species)")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("friendSelection.friend.\(friend.id)")
    }

    private func rowText(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
            Text(detail)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
        }
    }

    private func radio(isSelected: Bool) -> some View {
        Image(isSelected ? "character_generation_check_on" : "character_generation_check_off")
            .accessibilityHidden(true)
    }
}
