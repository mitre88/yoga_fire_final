/*
 YogaFireApp.swift
 Punto de entrada principal de la app Yoga Fire.
 Configura SwiftData, el UserStreak inicial y la navegación raíz.
*/

import SwiftUI
import SwiftData

// MARK: - App Entry Point

enum LaunchScene: String {
    case home
    case detail
    case timer
}

enum LaunchConfiguration {
    static var screenshotScene: LaunchScene? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let flagIndex = arguments.firstIndex(of: "-codex-screenshot-scene"),
              arguments.indices.contains(flagIndex + 1) else {
            return nil
        }

        return LaunchScene(rawValue: arguments[flagIndex + 1].lowercased())
    }
}

struct LaunchRootView: View {
    var body: some View {
        if let scene = LaunchConfiguration.screenshotScene {
            ScreenshotSceneView(scene: scene)
        } else {
            RootView()
        }
    }
}

private struct ScreenshotSceneView: View {
    let scene: LaunchScene

    var body: some View {
        switch scene {
        case .home:
            NavigationStack {
                HomeView()
            }
        case .detail:
            RoutineDetailView(routine: RoutineDataProvider.lowerBack1)
        case .timer:
            ExerciseTimerView(routine: RoutineDataProvider.lowerBack1)
        }
    }
}

@main
struct YogaFireApp: App {

    var body: some Scene {
        WindowGroup {
            LaunchRootView()
        }
        // Configurar el contenedor de SwiftData con todos los modelos persistidos
        .modelContainer(for: [
            FavoriteRoutine.self,
            CompletedRoutine.self,
            UserStreak.self,
            ExerciseRecord.self
        ])
    }
}
