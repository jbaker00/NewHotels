import Foundation
import FirebaseFirestore

struct GoogleSheetsService {
    private static let csvURL = "https://docs.google.com/spreadsheets/d/13stB3ax1r8wSy5UspK3lW8ED8qYZk9yCsAxMxcJiPw4/export?format=csv&gid=88390923"

    static func fetchHotels() async throws -> [Hotel] {
        guard let url = URL(string: csvURL) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        guard let csvString = String(data: data, encoding: .utf8) else {
            throw URLError(.cannotDecodeContentData)
        }

        return parseCSV(csvString)
    }

    private static func parseCSV(_ csv: String) -> [Hotel] {
        var lines = csv.components(separatedBy: "\n")
        guard lines.count > 1 else { return [] }

        let header = parseCSVRow(lines.removeFirst())
        let colIndex = Dictionary(uniqueKeysWithValues: header.enumerated().map { ($1.trimmingCharacters(in: .whitespaces), $0) })

        func col(_ name: String, from row: [String]) -> String {
            guard let idx = colIndex[name], idx < row.count else { return "" }
            return row[idx].trimmingCharacters(in: .whitespacesAndNewlines)
        }

        var hotels: [Hotel] = []
        for line in lines {
            let row = parseCSVRow(line)
            guard row.count > 1 else { continue }

            let name = col("HOTEL NAME", from: row)
            guard !name.isEmpty else { continue }

            let openingMonthStr = col("OPENING MONTH", from: row)
            let openingDate = parseOpeningDate(openingMonthStr)

            let roomsStr = col("ROOMS", from: row).replacingOccurrences(of: ",", with: "")
            let rooms = Int(roomsStr) ?? 0

            let hotel = Hotel(
                id: "gs-\(name.lowercased().filter { $0.isLetter || $0.isNumber }.prefix(32))",
                name: name,
                island: col("STATE", from: row),
                country: col("COUNTRY", from: row),
                city: col("CITY", from: row),
                openingDate: openingDate,
                stars: 0,
                brand: col("Hotel Brand", from: row),
                rooms: rooms,
                description: "",
                imageURL: "",
                websiteURL: col("WEBSITE LINK", from: row),
                amenities: [],
                pricePerNight: 0,
                currency: "USD",
                isOpen: openingDate.dateValue() <= Date()
            )
            hotels.append(hotel)
        }
        return hotels
    }

    private static func parseOpeningDate(_ value: String) -> Timestamp {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        if let date = formatter.date(from: value) {
            return Timestamp(date: date)
        }
        return Timestamp(date: Date())
    }

    /// Parses a single CSV row, handling quoted fields that may contain commas.
    private static func parseCSVRow(_ row: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false

        for char in row {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == "," && !inQuotes {
                fields.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        fields.append(current)
        return fields
    }
}
