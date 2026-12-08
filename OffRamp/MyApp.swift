import SwiftUI
import SwiftData

@main
struct MyApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @Environment(\.scenePhase) private var scenePhase
    let container: ModelContainer
    @State private var homeViewModel: HomeViewModel
    @State private var showSplash: Bool = true
    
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
            ZStack {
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
                            homeViewModel.refresh()
                            withAnimation(.easeInOut(duration: 0.3)) {
                                hasCompletedOnboarding = true
                            }
                        }
                    }
                }
                .onOpenURL { url in
                    guard url.scheme == "offramp" else { return }
                }

                if showSplash {
                    SplashScreenView {
                        withAnimation(.easeOut(duration: 0.35)) {
                            showSplash = false
                        }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
        }
        .modelContainer(container)
    }
}
