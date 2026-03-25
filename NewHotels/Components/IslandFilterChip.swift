import SwiftUI

struct IslandFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .darkNavy)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.oceanBlueHex : Color.white)
                        .shadow(
                            color: isSelected ? Color.oceanBlueHex.opacity(0.4) : Color.black.opacity(0.08),
                            radius: isSelected ? 6 : 3,
                            x: 0,
                            y: isSelected ? 3 : 1
                        )
                )
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color.clear : Color.gray.opacity(0.2),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    HStack {
        IslandFilterChip(title: "All", isSelected: true, action: {})
        IslandFilterChip(title: "Jamaica", isSelected: false, action: {})
        IslandFilterChip(title: "Barbados", isSelected: false, action: {})
    }
    .padding()
    .background(Color.lightBackground)
}
