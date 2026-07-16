import Foundation

struct SayingEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    /// Every timestamp this phrase was logged as "said again".
    var occurrences: [Date]
    var createdDate: Date

    init(
        id: UUID = UUID(),
        text: String,
        occurrences: [Date] = [],
        createdDate: Date = Date()
    ) {
        self.id = id
        self.text = text
        self.occurrences = occurrences.isEmpty ? [createdDate] : occurrences
        self.createdDate = createdDate
    }

    var count: Int { occurrences.count }

    var lastSaid: Date { occurrences.max() ?? createdDate }

    mutating func logAgain(now: Date = Date()) {
        occurrences.append(now)
    }
}
