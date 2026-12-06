import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class SummaryViewModel {
    private let modelContext: ModelContext
    private let service: SessionIngestionService

    var scopeDays: Int = 1 {
        didSet { loadSessions() }
    }
    private(set) var filteredSessions: [ScrollSession] = []

    init(modelContext: ModelContext, service: SessionIngestionService? = nil) {
        self.modelContext = modelContext
        self.service = service ?? SessionIngestionService()
        loadSessions()
    }

    func loadSessions() {
        let cutoff = Calendar.current.date(
            byAdding: .day,
            value: -(scopeDays - 1),
            to: Calendar.current.startOfDay(for: .now)
        ) ?? .now
        filteredSessions = service.fetchSessions(since: cutoff, in: modelContext)
    }
}
