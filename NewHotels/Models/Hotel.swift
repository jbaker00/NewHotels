import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift

struct Hotel: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var island: String
    var country: String
    var city: String
    var openingDate: Timestamp
    var stars: Int
    var brand: String
    var rooms: Int
    var description: String
    var imageURL: String
    var websiteURL: String
    var amenities: [String]
    var pricePerNight: Double
    var currency: String
    var isOpen: Bool

    // MARK: - Computed Properties

    var starsString: String {
        let clamped = max(0, min(5, stars))
        return String(repeating: "★", count: clamped) + String(repeating: "☆", count: 5 - clamped)
    }

    var formattedPrice: String {
        let symbol: String
        switch currency.uppercased() {
        case "USD": symbol = "$"
        case "EUR": symbol = "€"
        case "GBP": symbol = "£"
        case "CAD": symbol = "CA$"
        default: symbol = currency + " "
        }
        let formatted = String(format: "%.0f", pricePerNight)
        return "\(symbol)\(formatted)/night"
    }

    var openingDateString: String {
        let date = openingDate.dateValue()
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    var isComingSoon: Bool {
        return !isOpen
    }
}
