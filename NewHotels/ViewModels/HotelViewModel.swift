import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift
import Combine

@MainActor
class HotelViewModel: ObservableObject {
    @Published var hotels: [Hotel] = []
    @Published var isLoading: Bool = false
    @Published var selectedCountry: String? = nil
    @Published var showComingSoonOnly: Bool = false
    @Published var errorMessage: String? = nil
    @Published var resolvedImageURLs: [String: String] = [:]

    private var firestoreHotels: [Hotel] = []
    private var sheetsHotels: [Hotel] = []

    private var listener: ListenerRegistration?
    private let db = Firestore.firestore()

    init() {
        fetchHotels()
        Task { await fetchGoogleSheetsHotels() }
    }

    deinit {
        listener?.remove()
    }

    // MARK: - Merging & Filtering

    private func mergeHotels() {
        let cutoff = Calendar.current.date(byAdding: .month, value: -24, to: Date()) ?? Date()

        var seen = Set(firestoreHotels.compactMap(\.id))
        let newSheetsHotels = sheetsHotels.filter { hotel in
            guard let id = hotel.id else { return true }
            return seen.insert(id).inserted
        }

        hotels = (firestoreHotels + newSheetsHotels)
            .filter { $0.openingDate.dateValue() >= cutoff }
            .sorted { $0.openingDate.dateValue() > $1.openingDate.dateValue() }

        fetchMissingImages()
    }

    var filteredHotels: [Hotel] {
        hotels.filter { hotel in
            let countryMatch: Bool
            if let country = selectedCountry {
                countryMatch = hotel.country == country
            } else {
                countryMatch = true
            }

            let openMatch: Bool
            if showComingSoonOnly {
                openMatch = hotel.isComingSoon
            } else {
                openMatch = true
            }

            return countryMatch && openMatch
        }
    }

    var availableCountries: [String] {
        let countries = hotels.map { $0.country }.filter { !$0.isEmpty }
        return Array(Set(countries)).sorted()
    }

    // MARK: - Google Sheets

    private func fetchGoogleSheetsHotels() async {
        do {
            let fetched = try await GoogleSheetsService.fetchHotels()
            sheetsHotels = fetched
            mergeHotels()
        } catch {
            // Sheets fetch failure is non-fatal; Firestore data still shows
        }
    }

    // MARK: - Firestore

    func fetchHotels() {
        isLoading = true
        errorMessage = nil
        listener?.remove()

        listener = db.collection("new_hotels")
            .order(by: "openingDate", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false

                if let error = error {
                    self.errorMessage = error.localizedDescription
                    return
                }

                guard let documents = snapshot?.documents else {
                    self.firestoreHotels = []
                    self.mergeHotels()
                    return
                }

                self.firestoreHotels = documents.compactMap { doc in
                    try? doc.data(as: Hotel.self)
                }
                self.mergeHotels()
            }
    }

    // MARK: - Image Fetching (Google Places)

    private func fetchMissingImages() {
        guard !Secrets.googlePlacesAPIKey.isEmpty else { return }

        for hotel in hotels {
            guard let id = hotel.id,
                  hotel.imageURL.isEmpty,
                  resolvedImageURLs[id] == nil else { continue }

            Task {
                if let url = await PlacesService.fetchPhotoURL(for: hotel) {
                    self.resolvedImageURLs[id] = url
                }
            }
        }
    }
}
