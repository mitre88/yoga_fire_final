/*
 DashboardViewModel.swift
 ViewModel del Dashboard de Yoga Fire.
 Maneja estadísticas, historial y el Bendometer.
*/

import SwiftUI
import SwiftData

// MARK: - DashboardTab

enum DashboardTab: String, CaseIterable {
    case stats = "STATS"
    case history = "HISTORY"
}

// MARK: - DashboardViewModel

/// ViewModel del Dashboard con estadísticas y historial.
@Observable
@MainActor
final class DashboardViewModel {

    // MARK: - Estado

    var selectedTab: DashboardTab = .stats

    // MARK: - Computed desde UserStreak

    /// Etiqueta del Bendometer como porcentaje.
    func bendometerLabel(streak: UserStreak?) -> String {
        guard let streak = streak else { return "0%" }
        return "\(Int(streak.bendometer))%"
    }

    /// Progreso del Bendometer (0.0 - 1.0)
    func bendometerProgress(streak: UserStreak?) -> Double {
        guard let streak = streak else { return 0 }
        return streak.bendometer / 100.0
    }

    // MARK: - Historial

    /// Agrupa los historiales por semana para mostrar en el calendar view.
    func weeklyCalendar() -> [(Date, Bool)] {
        let calendar = Calendar.current
        let today = Date()

        // Generar los últimos 7 días
        return (0..<7).compactMap { dayOffset -> (Date, Bool)? in
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else {
                return nil
            }
            return (date, false) // El estado "completado" se llena en la vista
        }.reversed()
    }

    /// Días de la semana abreviados para el calendario.
    let weekDayAbbreviations: [String] = {
        let calendar = Calendar.current
        let today = Date()
        return (0..<7).compactMap { offset -> String? in
            guard let date = calendar.date(byAdding: .day, value: -6 + offset, to: today) else {
                return nil
            }
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            return String(formatter.string(from: date).prefix(2))
        }
    }()
}
