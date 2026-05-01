import SwiftUI

struct SavedView: View {
    @EnvironmentObject var viewModel: HotelViewModel
    @AppStorage("savedHotelIDs") private var savedHotelIDsString: String = ""

    private var savedIDs: [String] {
        savedHotelIDsString
            .split(separator: ",")
            .map(String.init)
            .filter { !$0.isEmpty }
    }

    private var savedHotels: [Hotel] {
        viewModel.hotels.filter { hotel in
            guard let id = hotel.id else { return false }
            return savedIDs.contains(id)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                        .tint(Color.oceanBlueHex)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if savedHotels.isEmpty {
                    SavedEmptyState()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(savedHotels) { hotel in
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
            }
            .background(Color.lightBackground.ignoresSafeArea())
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Empty State

private struct SavedEmptyState: View {
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.oceanBlueHex.opacity(0.08))
                    .frame(width: 100, height: 100)

                Image(systemName: "tree.fill")
                    .font(.system(size: 44))
                    .foregroundColor(Color.turquoiseAccent.opacity(0.6))
            }

            VStack(spacing: 8) {
                Text("No Saved Hotels")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.darkNavy)

                Text("Tap the heart icon on any hotel\nto save it here for later.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 40)
    }
}
