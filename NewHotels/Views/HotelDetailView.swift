import SwiftUI

struct HotelDetailView: View {
    let hotel: Hotel

    @AppStorage("savedHotelIDs") private var savedHotelIDsString: String = ""
    @Environment(\.dismiss) private var dismiss

    private var savedIDs: [String] {
        savedHotelIDsString.split(separator: ",").map(String.init)
    }

    private var isSaved: Bool {
        guard let id = hotel.id else { return false }
        return savedIDs.contains(id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // MARK: - Hero Image
                AsyncImage(url: URL(string: hotel.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.oceanBlueHex.opacity(0.2))
                            .frame(height: 280)
                            .overlay(ProgressView().tint(Color.oceanBlueHex))
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(maxWidth: .infinity)
                            .frame(height: 280)
                            .clipped()
                    case .failure:
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.oceanBlueHex, Color.turquoiseAccent],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 280)
                            .overlay(
                                Image(systemName: "building.2.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white.opacity(0.5))
                            )
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 280)
                    }
                }
                .ignoresSafeArea(edges: .top)

                // MARK: - Content
                VStack(alignment: .leading, spacing: 20) {

                    // Name + Badge
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hotel.name)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.darkNavy)

                            Text(hotel.brand)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Text(hotel.isOpen ? "NOW OPEN" : "COMING SOON")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(hotel.isOpen ? Color.turquoiseAccent : Color.coralAccent)
                            )
                    }

                    // Star Rating
                    if hotel.stars > 0 {
                        HStack(spacing: 4) {
                            ForEach(1...5, id: \.self) { index in
                                Image(systemName: index <= hotel.stars ? "star.fill" : "star")
                                    .foregroundColor(index <= hotel.stars ? .yellow : .gray.opacity(0.4))
                                    .font(.system(size: 16))
                            }
                            Text("\(hotel.stars)-star")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.leading, 4)
                        }
                    }

                    Divider()

                    // Location + Date Row
                    HStack(spacing: 20) {
                        InfoPill(icon: "mappin.circle.fill", text: "\(hotel.city), \(hotel.country)", color: .oceanBlueHex)
                        InfoPill(icon: "calendar", text: hotel.openingDateString, color: .turquoiseAccent)
                    }

                    // Price / Rooms
                    HStack {
                        if hotel.pricePerNight > 0 {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Starting from")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(hotel.formattedPrice)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.oceanBlueHex)
                            }
                            Spacer()
                        }

                        if hotel.rooms > 0 {
                            VStack(alignment: hotel.pricePerNight > 0 ? .trailing : .leading, spacing: 2) {
                                Text("Rooms")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(hotel.rooms)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.darkNavy)
                            }
                            if hotel.pricePerNight == 0 { Spacer() }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.lightBackground)
                    )

                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About")
                            .font(.headline)
                            .foregroundColor(.darkNavy)

                        Text(hotel.description)
                            .font(.body)
                            .foregroundColor(.darkNavy.opacity(0.8))
                            .lineSpacing(4)
                    }

                    // Amenities
                    if !hotel.amenities.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Amenities")
                                .font(.headline)
                                .foregroundColor(.darkNavy)

                            FlowLayout(spacing: 8) {
                                ForEach(hotel.amenities, id: \.self) { amenity in
                                    AmenityChip(title: amenity)
                                }
                            }
                        }
                    }

                    // Website Button
                    if let url = URL(string: hotel.websiteURL), !hotel.websiteURL.isEmpty {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "globe")
                                Text("Visit Website")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.oceanBlueHex)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .padding(20)
            }
        }
        .background(Color.lightBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: toggleSave) {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .foregroundColor(isSaved ? .coralAccent : .primary)
                        .font(.system(size: 18))
                }
            }
        }
    }

    private func toggleSave() {
        guard let id = hotel.id else { return }
        var ids = savedIDs
        if let index = ids.firstIndex(of: id) {
            ids.remove(at: index)
        } else {
            ids.append(id)
        }
        savedHotelIDsString = ids.joined(separator: ",")
    }
}

// MARK: - Helper Views

private struct InfoPill: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        Label(text, systemImage: icon)
            .font(.subheadline)
            .foregroundColor(color)
            .lineLimit(1)
    }
}

private struct AmenityChip: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.oceanBlueHex)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.oceanBlueHex.opacity(0.1))
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.oceanBlueHex.opacity(0.3), lineWidth: 1)
            )
    }
}

// MARK: - Flow Layout

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let containerWidth = proposal.width ?? .infinity
        var height: CGFloat = 0
        var currentRowWidth: CGFloat = 0
        var currentRowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentRowWidth + size.width > containerWidth && currentRowWidth > 0 {
                height += currentRowHeight + spacing
                currentRowWidth = 0
                currentRowHeight = 0
            }
            currentRowWidth += size.width + spacing
            currentRowHeight = max(currentRowHeight, size.height)
        }
        height += currentRowHeight
        return CGSize(width: containerWidth, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
