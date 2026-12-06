import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class ReflectionViewModel {
    private let modelContext: ModelContext
    private let service: SessionIngestionService

    var mood: ReflectionMood = .neutral
    var driver: ScrollDriver = .unwinding
    var intention: String = ""

    init(modelContext: ModelContext, service: SessionIngestionService? = nil) {
        self.modelContext = modelContext
        self.service = service ?? SessionIngestionService()
    }

    func saveReflection() {
        service.saveReflection(
            mood: mood,
            driver: driver,
            intention: intention,
            in: modelContext
        )
    }
}
