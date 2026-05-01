import Foundation

struct PlacesService {
    private static let searchURL = "https://places.googleapis.com/v1/places:searchText"

    /// Returns a photo URL for the given hotel, or nil if unavailable / no API key set.
    static func fetchPhotoURL(for hotel: Hotel) async -> String? {
        let key = Secrets.googlePlacesAPIKey
        guard !key.isEmpty else { return nil }

        // Build a specific query using name + city + country
        let query = [hotel.name, hotel.city, hotel.country]
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        guard let url = URL(string: searchURL) else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "X-Goog-Api-Key")
        request.setValue("places.photos", forHTTPHeaderField: "X-Goog-FieldMask")

        let body: [String: Any] = ["textQuery": query, "maxResultCount": 1]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        guard let (data, _) = try? await URLSession.shared.data(for: request) else { return nil }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let places = json["places"] as? [[String: Any]],
              let first = places.first,
              let photos = first["photos"] as? [[String: Any]],
              let photoName = photos.first?["name"] as? String else { return nil }

        return "https://places.googleapis.com/v1/\(photoName)/media?maxHeightPx=800&key=\(key)"
    }
}
