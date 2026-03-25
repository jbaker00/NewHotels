import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift
import Combine

@MainActor
class HotelViewModel: ObservableObject {
    @Published var hotels: [Hotel] = []
    @Published var isLoading: Bool = false
    @Published var selectedIsland: String? = nil
    @Published var showComingSoonOnly: Bool = false
    @Published var errorMessage: String? = nil

    private var listener: ListenerRegistration?
    private let db = Firestore.firestore()

    init() {
        fetchHotels()
    }

    deinit {
        listener?.remove()
    }

    // MARK: - Computed Properties

    var filteredHotels: [Hotel] {
        hotels.filter { hotel in
            let islandMatch: Bool
            if let island = selectedIsland {
                islandMatch = hotel.island == island
            } else {
                islandMatch = true
            }

            let openMatch: Bool
            if showComingSoonOnly {
                openMatch = hotel.isComingSoon
            } else {
                openMatch = true
            }

            return islandMatch && openMatch
        }
    }

    var availableIslands: [String] {
        let islands = hotels.map { $0.island }
        return Array(Set(islands)).sorted()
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
                    self.hotels = []
                    return
                }

                self.hotels = documents.compactMap { doc in
                    try? doc.data(as: Hotel.self)
                }
            }
    }
}
