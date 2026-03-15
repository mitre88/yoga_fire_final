/*
 RootView.swift
 Vista raíz que decide si mostrar el onboarding o la app principal.
 Maneja el estado global del streak del usuario.
*/

import SwiftUI
import SwiftData

// MARK: - RootView

/// Vista raíz que controla la navegación inicial.
struct RootView: View {

    // Consultar si existe un UserStreak ya creado
    @Query private var streaks: [UserStreak]
    @Environment(\.modelContext) private var modelContext

    // Estado de onboarding
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasSetStreakGoal") private var hasSetStreakGoal = false

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                // Mostrar onboarding de metas de streak
                StreakGoalView(hasCompletedOnboarding: $hasCompletedOnboarding)
            } else {
                // App principal con TabView
                MainTabView()
            }
        }
        .onAppear {
            // Crear el UserStreak si no existe
            if streaks.isEmpty {
                let newStreak = UserStreak()
                modelContext.insert(newStreak)
            }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [
            FavoriteRoutine.self,
            CompletedRoutine.self,
            UserStreak.self,
            ExerciseRecord.self
        ])
        .preferredColorScheme(.dark)
}
