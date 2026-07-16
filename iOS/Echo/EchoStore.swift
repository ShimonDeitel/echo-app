import Foundation

@MainActor
final class EchoStore: ObservableObject {
    @Published private(set) var sayings: [SayingEntry] = []

    static let freeSayingLimit = 5

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("echo_sayings.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
        if sayings.isEmpty {
            seedDefaults()
        }
    }

    private func seedDefaults() {
        sayings = [
            SayingEntry(text: "As I mentioned before...", occurrences: [
                Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
                Calendar.current.date(byAdding: .day, value: -3, to: Date())!
            ]),
            SayingEntry(text: "Long story short", occurrences: [Date()])
        ]
        save()
    }

    func canAddSaying(isPro: Bool) -> Bool {
        isPro || sayings.count < Self.freeSayingLimit
    }

    @discardableResult
    func addSaying(text: String, isPro: Bool) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, canAddSaying(isPro: isPro) else { return false }
        sayings.append(SayingEntry(text: trimmed))
        save()
        return true
    }

    func updateSaying(_ id: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = sayings.firstIndex(where: { $0.id == id }) else { return }
        sayings[idx].text = trimmed
        save()
    }

    /// The quirky signature feature: "I said this again" — logs a fresh
    /// occurrence timestamp for a phrase without creating a duplicate entry,
    /// so its repeat-heat visibly climbs.
    func logAgain(_ id: UUID) {
        guard let idx = sayings.firstIndex(where: { $0.id == id }) else { return }
        sayings[idx].logAgain()
        save()
    }

    func deleteSaying(_ id: UUID) {
        sayings.removeAll { $0.id == id }
        save()
    }

    func moveSayings(from source: IndexSet, to destination: Int) {
        sayings.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func deleteAllData() {
        sayings = []
        seedDefaults()
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var sayings: [SayingEntry]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            sayings = decoded.sayings
        }
    }

    private func save() {
        let snapshot = Snapshot(sayings: sayings)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
