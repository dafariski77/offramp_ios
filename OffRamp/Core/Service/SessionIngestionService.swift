import Foundation
import SwiftData

@MainActor
final class SessionIngestionService {
    private let store: LaunchPassStore

    init(store: LaunchPassStore = LaunchPassStore()) {
        self.store = store
    }

    @discardableResult
    func ingestPendingSessions(into context: ModelContext) -> Int {
        let pending = store.drainPendingSessions()
        guard !pending.isEmpty else { return 0 }

        // Fetch most recent persisted session to detect <3 min rapid reopens
        var descriptor = FetchDescriptor<ScrollSession>(
            sortBy: [SortDescriptor(\.endedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        var lastEndedAt = (try? context.fetch(descriptor).first?.endedAt)

        let sorted = pending.sorted { $0.startedAt < $1.startedAt }
        for item in sorted {
            let isRapid: Bool
            if let prevEnd = lastEndedAt {
                isRapid = item.startedAt.timeIntervalSince(prevEnd) < 180
            } else {
                isRapid = false
            }

            let session = ScrollSession(
                id: item.id,
                bundleID: item.bundleID,
                appDisplayName: item.appDisplayName,
                startedAt: item.startedAt,
                endedAt: item.endedAt,
                sourceRaw: item.sourceRaw,
                clipsCount: item.clipsCount,
                intentTag: item.intentTag,
                isRapidReopen: isRapid
            )
            context.insert(session)
            lastEndedAt = max(lastEndedAt ?? item.endedAt, item.endedAt)
        }

        try? context.save()
        return sorted.count
    }

    func ensureDefaultPreferences(in context: ModelContext) -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let created = UserPreferences()
        context.insert(created)
        try? context.save()
        return created
    }
}
