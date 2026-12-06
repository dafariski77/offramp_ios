import SwiftUI
import SwiftData

@main
struct MyApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @Environment(\.scenePhase) private var scenePhase
    let container: ModelContainer
    @State private var homeViewModel: HomeViewModel
    
    init() {
        do {
            let container = try ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self)
            self.container = container
            let service = SessionIngestionService()
            _homeViewModel = State(initialValue: HomeViewModel(modelContext: container.mainContext, service: service))
        } catch {
            fatalError("Failed to initialize SwiftData ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    HomeView(viewModel: homeViewModel)
                        .onChange(of: scenePhase, initial: true) { _, newPhase in
                            if newPhase == .active {
                                homeViewModel.onSceneActive()
                            }
                        }
                } else {
                    OnboardingView {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            hasCompletedOnboarding = true
                        }
                    }
                }
            }
            .onOpenURL { url in
                guard url.scheme == "offramp" else { return }
            }
        }
        .modelContainer(container)
    }
}
