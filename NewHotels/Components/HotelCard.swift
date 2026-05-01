import SwiftUI

struct HotelCard: View {
    let hotel: Hotel
    var resolvedImageURL: String? = nil

    private var effectiveImageURL: String {
        resolvedImageURL ?? hotel.imageURL
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - Image with gradient overlay
            ZStack(alignment: .bottomLeading) {
                imageContent
                    .frame(maxWidth: .infinity)
                    .aspectRatio(16/9, contentMode: .fill)
                    .clipped()

                // Gradient overlay
                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.65)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                // Hotel name + stars overlay
                VStack(alignment: .leading, spacing: 2) {
                    Text(hotel.name)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .lineLimit(2)

                    if hotel.stars > 0 {
                        Text(hotel.starsString)
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 10)

                // Status badge
                VStack {
                    HStack {
                        Spacer()
                        StatusBadge(isOpen: hotel.isOpen)
                    }
                    Spacer()
                }
                .padding(10)
            }
            .frame(maxWidth: .infinity)

            // MARK: - Card Info
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label("\(hotel.city), \(hotel.country)", systemImage: "mappin.circle.fill")
                        .font(.subheadline)
                        .foregroundColor(.darkNavy.opacity(0.75))
                        .lineLimit(1)

                    Spacer()

                    Text(hotel.openingDateString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text(hotel.brand)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    Spacer()

                    if hotel.pricePerNight > 0 {
                        Text(hotel.formattedPrice)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.oceanBlueHex)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
    }

    @ViewBuilder
    private var imageContent: some View {
        if effectiveImageURL.isEmpty {
            hotelPlaceholder
        } else {
            AsyncImage(url: URL(string: effectiveImageURL)) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.oceanBlueHex.opacity(0.15))
                        .overlay(ProgressView().tint(Color.oceanBlueHex))
                case .success(let image):
                    image.resizable().aspectRatio(contentMode: .fill)
                case .failure:
                    hotelPlaceholder
                @unknown default:
                    hotelPlaceholder
                }
            }
        }
    }

    private var hotelPlaceholder: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.oceanBlueHex.opacity(0.6), Color.turquoiseAccent.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Image(systemName: "building.2.fill")
                    .font(.system(size: 44))
                    .foregroundColor(.white.opacity(0.5))
            )
    }
}

// MARK: - Status Badge

private struct StatusBadge: View {
    let isOpen: Bool

    var body: some View {
        Text(isOpen ? "OPEN" : "SOON")
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(isOpen ? Color.turquoiseAccent : Color.coralAccent)
            )
    }
}
