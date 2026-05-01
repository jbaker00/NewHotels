import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var viewModel: HotelViewModel
    @State private var searchText: String = ""
    @State private var filterMode: FilterMode = .all

    enum FilterMode: String, CaseIterable {
        case all = "All"
        case open = "Now Open"
        case soon = "Coming Soon"
    }

    private var displayedHotels: [Hotel] {
        let base = viewModel.filteredHotels

        let statusFiltered: [Hotel]
        switch filterMode {
        case .all:
            statusFiltered = base
        case .open:
            statusFiltered = base.filter { $0.isOpen }
        case .soon:
            statusFiltered = base.filter { $0.isComingSoon }
        }

        guard !searchText.isEmpty else { return statusFiltered }
        let query = searchText.lowercased()
        return statusFiltered.filter {
            $0.name.lowercased().contains(query) ||
            $0.country.lowercased().contains(query) ||
            $0.city.lowercased().contains(query) ||
            $0.brand.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // MARK: - Hero Banner
                    HeroBanner()

                    VStack(spacing: 16) {
                        // MARK: - Segmented Filter
                        Picker("Filter", selection: $filterMode) {
                            ForEach(FilterMode.allCases, id: \.self) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)

                        // MARK: - Country Filter Chips
                        if !viewModel.availableCountries.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    IslandFilterChip(
                                        title: "All Countries",
                                        isSelected: viewModel.selectedCountry == nil
                                    ) {
                                        viewModel.selectedCountry = nil
                                    }

                                    ForEach(viewModel.availableCountries, id: \.self) { country in
                                        IslandFilterChip(
                                            title: country,
                                            isSelected: viewModel.selectedCountry == country
                                        ) {
                                            viewModel.selectedCountry = country == viewModel.selectedCountry ? nil : country
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 4)
                            }
                        }

                        // MARK: - Hotel List
                        if viewModel.isLoading {
                            VStack(spacing: 16) {
                                ForEach(0..<3, id: \.self) { _ in
                                    ShimmerCard()
                                }
                            }
                            .padding(.horizontal)
                        } else if displayedHotels.isEmpty {
                            EmptyStateView(
                                icon: "magnifyingglass",
                                title: "No Hotels Found",
                                message: "Try adjusting your filters or search terms."
                            )
                            .padding(.top, 40)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(displayedHotels) { hotel in
                                    NavigationLink(destination: HotelDetailView(hotel: hotel)) {
                                        HotelCard(
                                            hotel: hotel,
                                            resolvedImageURL: viewModel.resolvedImageURLs[hotel.id ?? ""]
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
            .background(Color.lightBackground.ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Search hotels, countries, brands...")
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Hero Banner

private struct HeroBanner: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [
                    Color.oceanBlueHex,
                    Color.oceanBlueHex.opacity(0.85),
                    Color.turquoiseAccent.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(maxWidth: .infinity)
            .frame(height: 180)

            // Decorative circles
            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 200, height: 200)
                .offset(x: 160, y: -20)

            Circle()
                .fill(Color.turquoiseAccent.opacity(0.15))
                .frame(width: 120, height: 120)
                .offset(x: 260, y: 30)

            VStack(alignment: .leading, spacing: 6) {
                Text("New Hotels Worldwide")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("Discover the latest openings globally")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Shimmer Card

private struct ShimmerCard: View {
    @State private var shimmerOffset: CGFloat = -300

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(Color.gray.opacity(0.15))
                .aspectRatio(16/9, contentMode: .fill)

            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.15))
                    .frame(height: 14)
                    .frame(maxWidth: .infinity)

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.12))
                    .frame(height: 12)
                    .frame(width: 140)
            }
            .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.oceanBlueHex.opacity(0.4))

            Text(title)
                .font(.headline)
                .foregroundColor(.darkNavy)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
