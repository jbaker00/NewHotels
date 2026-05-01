import SwiftUI

struct CountriesView: View {
    @EnvironmentObject var viewModel: HotelViewModel

    private static let countryFlags: [String: String] = [
        "United States": "🇺🇸", "USA": "🇺🇸",
        "United Kingdom": "🇬🇧", "UK": "🇬🇧",
        "France": "🇫🇷", "Germany": "🇩🇪", "Italy": "🇮🇹",
        "Spain": "🇪🇸", "Portugal": "🇵🇹", "Greece": "🇬🇷",
        "Netherlands": "🇳🇱", "Switzerland": "🇨🇭", "Austria": "🇦🇹",
        "Japan": "🇯🇵", "China": "🇨🇳", "South Korea": "🇰🇷",
        "India": "🇮🇳", "Thailand": "🇹🇭", "Vietnam": "🇻🇳",
        "Indonesia": "🇮🇩", "Malaysia": "🇲🇾", "Singapore": "🇸🇬",
        "Philippines": "🇵🇭", "Australia": "🇦🇺", "New Zealand": "🇳🇿",
        "UAE": "🇦🇪", "United Arab Emirates": "🇦🇪",
        "Saudi Arabia": "🇸🇦", "Qatar": "🇶🇦", "Bahrain": "🇧🇭",
        "Turkey": "🇹🇷", "Israel": "🇮🇱", "Jordan": "🇯🇴",
        "Egypt": "🇪🇬", "Morocco": "🇲🇦", "South Africa": "🇿🇦",
        "Kenya": "🇰🇪", "Tanzania": "🇹🇿", "Ethiopia": "🇪🇹",
        "Nigeria": "🇳🇬", "Ghana": "🇬🇭",
        "Mexico": "🇲🇽", "Canada": "🇨🇦", "Brazil": "🇧🇷",
        "Argentina": "🇦🇷", "Colombia": "🇨🇴", "Peru": "🇵🇪",
        "Chile": "🇨🇱", "Dominican Republic": "🇩🇴",
        "Jamaica": "🇯🇲", "Bahamas": "🇧🇸", "Cuba": "🇨🇺",
        "Puerto Rico": "🇵🇷", "Barbados": "🇧🇧", "Trinidad and Tobago": "🇹🇹",
        "Maldives": "🇲🇻", "Sri Lanka": "🇱🇰", "Nepal": "🇳🇵",
        "Cambodia": "🇰🇭", "Myanmar": "🇲🇲", "Laos": "🇱🇦",
        "Taiwan": "🇹🇼", "Hong Kong": "🇭🇰", "Macau": "🇲🇴",
        "Sweden": "🇸🇪", "Norway": "🇳🇴", "Denmark": "🇩🇰",
        "Finland": "🇫🇮", "Poland": "🇵🇱", "Czech Republic": "🇨🇿",
        "Hungary": "🇭🇺", "Romania": "🇷🇴", "Croatia": "🇭🇷",
        "Russia": "🇷🇺", "Ukraine": "🇺🇦",
    ]

    private func flag(for country: String) -> String {
        Self.countryFlags[country] ?? "🌍"
    }

    private func hotelCount(for country: String) -> Int {
        viewModel.hotels.filter { $0.country == country }.count
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                        .tint(Color.oceanBlueHex)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.availableCountries.isEmpty {
                    EmptyStateView(
                        icon: "map",
                        title: "No Countries Yet",
                        message: "Hotel data is loading. Pull to refresh."
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(viewModel.availableCountries, id: \.self) { country in
                                NavigationLink {
                                    CountryHotelListView(country: country)
                                        .environmentObject(viewModel)
                                } label: {
                                    CountryCard(
                                        country: country,
                                        flag: flag(for: country),
                                        count: hotelCount(for: country)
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
            .navigationTitle("Countries")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Country Card

private struct CountryCard: View {
    let country: String
    let flag: String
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

                Text(flag)
                    .font(.system(size: 32))
            }

            Text(country)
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

// MARK: - Country Hotel List

struct CountryHotelListView: View {
    @EnvironmentObject var viewModel: HotelViewModel
    let country: String

    private var countryHotels: [Hotel] {
        viewModel.hotels.filter { $0.country == country }
    }

    var body: some View {
        ScrollView {
            if countryHotels.isEmpty {
                EmptyStateView(
                    icon: "building.2",
                    title: "No Hotels",
                    message: "No hotels found for \(country)."
                )
                .padding(.top, 60)
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(countryHotels) { hotel in
                        NavigationLink(destination: HotelDetailView(hotel: hotel)) {
                            HotelCard(
                                hotel: hotel,
                                resolvedImageURL: viewModel.resolvedImageURLs[hotel.id ?? ""]
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
        }
        .background(Color.lightBackground.ignoresSafeArea())
        .navigationTitle(country)
        .navigationBarTitleDisplayMode(.large)
    }
}
