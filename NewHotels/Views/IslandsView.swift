import SwiftUI

struct IslandsView: View {
    @EnvironmentObject var viewModel: HotelViewModel

    // Map islands to tropical emojis
    private let islandEmojis: [String: String] = [
        "Jamaica": "🌿",
        "Barbados": "🌊",
        "Turks & Caicos": "🐠",
        "Bahamas": "🦀",
        "St. Lucia": "🌋",
        "Aruba": "☀️",
        "Dominican Republic": "🌴",
        "Puerto Rico": "🦜",
        "Cayman Islands": "🐢",
        "Antigua": "⛵",
        "Trinidad & Tobago": "🦩",
        "Grenada": "🌺",
        "St. Kitts": "🏝️",
        "Martinique": "🌸",
        "Guadeloupe": "🌊",
        "Cuba": "🎶",
        "Haiti": "🏔️",
        "Virgin Islands": "🐬"
    ]

    private func emoji(for island: String) -> String {
        islandEmojis[island] ?? "🌴"
    }

    private func hotelCount(for island: String) -> Int {
        viewModel.hotels.filter { $0.island == island }.count
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading islands...")
                        .tint(Color.oceanBlueHex)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.availableIslands.isEmpty {
                    EmptyStateView(
                        icon: "map",
                        title: "No Islands Yet",
                        message: "Hotel data is loading. Pull to refresh."
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(viewModel.availableIslands, id: \.self) { island in
                                NavigationLink {
                                    IslandHotelListView(island: island)
                                        .environmentObject(viewModel)
                                } label: {
                                    IslandCard(
                                        island: island,
                                        emoji: emoji(for: island),
                                        count: hotelCount(for: island)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                    }
                }
            }
            .background(Color.lightBackground.ignoresSafeArea())
            .navigationTitle("Islands")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Island Card

private struct IslandCard: View {
    let island: String
    let emoji: String
    let count: Int

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.oceanBlueHex.opacity(0.12), Color.turquoiseAccent.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)

                Text(emoji)
                    .font(.system(size: 32))
            }

            Text(island)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.darkNavy)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            Text("\(count) \(count == 1 ? "hotel" : "hotels")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground)
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
        )
    }
}

// MARK: - Island Hotel List

struct IslandHotelListView: View {
    @EnvironmentObject var viewModel: HotelViewModel
    let island: String

    private var islandHotels: [Hotel] {
        viewModel.hotels.filter { $0.island == island }
    }

    var body: some View {
        ScrollView {
            if islandHotels.isEmpty {
                EmptyStateView(
                    icon: "building.2",
                    title: "No Hotels",
                    message: "No hotels found for \(island)."
                )
                .padding(.top, 60)
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(islandHotels) { hotel in
                        NavigationLink(destination: HotelDetailView(hotel: hotel)) {
                            HotelCard(hotel: hotel)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
        }
        .background(Color.lightBackground.ignoresSafeArea())
        .navigationTitle(island)
        .navigationBarTitleDisplayMode(.large)
    }
}
