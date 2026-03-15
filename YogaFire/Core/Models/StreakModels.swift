/*
 StreakModels.swift
 Modelos de datos para el sistema de streaks y metas de la app.
 Persistidos con SwiftData para tracking diario.
*/

import SwiftUI
import SwiftData

// MARK: - UserStreak (SwiftData - persistida)

/// Estado del streak del usuario, persistido localmente.
@Model
final class UserStreak {
    /// Streak activo actual en días
    var currentStreak: Int
    /// Streak más largo alcanzado
    var longestStreak: Int
    /// Fecha de la última vez que se completó una rutina
    var lastCompletionDate: Date?
    /// Meta de streak elegida por el usuario
    var streakGoal: Int
    /// Nivel del "Bendometer" (0-100%)
    var bendometer: Double
    /// Total de rutinas completadas ever
    var totalRoutinesCompleted: Int
    /// Total de minutos de stretching
    var totalMinutesStretched: Int

    init() {
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastCompletionDate = nil
        self.streakGoal = 7
        self.bendometer = 0.0
        self.totalRoutinesCompleted = 0
        self.totalMinutesStretched = 0
    }

    /// Calcula si el streak está activo (completó algo hoy o ayer)
    var isStreakActive: Bool {
        guard let lastDate = lastCompletionDate else { return false }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let lastDay = calendar.startOfDay(for: lastDate)
        let daysDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 999
        return daysDiff <= 1
    }

    /// Progreso hacia la meta del streak (0.0 - 1.0)
    var streakProgress: Double {
        guard streakGoal > 0 else { return 0 }
        return min(Double(currentStreak) / Double(streakGoal), 1.0)
    }

    /// Días que faltan para alcanzar la meta
    var daysToGoal: Int {
        max(0, streakGoal - currentStreak)
    }

    /// Registra la compleción de una rutina y actualiza el streak
    func recordCompletion(minutes: Int) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        if let lastDate = lastCompletionDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let daysDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0

            switch daysDiff {
            case 0:
                // Ya se completó hoy, no cambiar el streak
                break
            case 1:
                // Día consecutivo: incrementar streak
                currentStreak += 1
                longestStreak = max(longestStreak, currentStreak)
            default:
                // Se rompió el streak
                currentStreak = 1
            }
        } else {
            // Primera vez
            currentStreak = 1
            longestStreak = 1
        }

        lastCompletionDate = .now
        totalRoutinesCompleted += 1
        totalMinutesStretched += minutes

        // Actualizar bendometer (+2% por día activo, máximo 100%)
        bendometer = min(bendometer + 2.0, 100.0)
    }
}

// MARK: - StreakGoalOption

/// Opciones de metas de streak disponibles para el usuario.
struct StreakGoalOption: Identifiable {
    let id: Int
    let days: Int
    let label: String
    let description: String
    let color: Color

    static let allOptions: [StreakGoalOption] = [
        StreakGoalOption(id: 3, days: 3, label: "3 day streak", description: "Good", color: Color(hex: "#4ECDC4")),
        StreakGoalOption(id: 7, days: 7, label: "7 day streak", description: "Great", color: Color(hex: "#45B7D1")),
        StreakGoalOption(id: 14, days: 14, label: "14 day streak", description: "Incredible", color: Color(hex: "#96CEB4")),
        StreakGoalOption(id: 30, days: 30, label: "30 day streak", description: "Outstanding", color: Color(hex: "#FF6B6B"))
    ]
}
