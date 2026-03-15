/*
 Exercise.swift
 Modelo de datos para ejercicios individuales de stretching.
 Incluye nombre, duración, descripción, color de fondo y símbolo SF.
*/

import SwiftUI
import SwiftData

// MARK: - Exercise Model

/// Representa un ejercicio individual dentro de una rutina.
@Model
final class ExerciseRecord {
    /// Identificador único del registro de ejercicio completado
    var id: UUID
    /// Nombre del ejercicio realizado
    var exerciseName: String
    /// Duración en segundos
    var durationSeconds: Int
    /// Fecha en que se completó
    var completedAt: Date

    init(exerciseName: String, durationSeconds: Int) {
        self.id = UUID()
        self.exerciseName = exerciseName
        self.durationSeconds = durationSeconds
        self.completedAt = .now
    }
}

// MARK: - Exercise (Struct - datos estáticos de contenido)

/// Datos estáticos de un ejercicio, no persistidos (se definen en código).
struct Exercise: Identifiable, Hashable {
    let id: UUID = UUID()
    /// Nombre del ejercicio
    let name: String
    /// Duración en segundos
    let duration: Int
    /// Descripción breve del ejercicio
    let description: String
    /// Nombre del SF Symbol para el ícono
    let symbolName: String
    /// Color de fondo del círculo del ejercicio
    let accentColor: Color

    /// Duración formateada como "0:30" o "1:00"
    var formattedDuration: String {
        let minutes = duration / 60
        let seconds = duration % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - BodyArea Enum

/// Áreas del cuerpo soportadas en la app.
enum BodyArea: String, CaseIterable, Identifiable, Codable {
    case hips = "Hips"
    case lowerBack = "Lower Back"
    case neck = "Neck"
    case shoulders = "Shoulders"
    case splits = "Splits"
    case hamstrings = "Hamstrings"
    case wakeUp = "Wake Up"

    var id: String { rawValue }

    /// Símbolo SF para el ícono del área
    var symbolName: String {
        switch self {
        case .hips: return "figure.yoga"
        case .lowerBack: return "figure.cooldown"
        case .neck: return "figure.mind.and.body"
        case .shoulders: return "figure.arms.open"
        case .splits: return "figure.flexibility"
        case .hamstrings: return "figure.run"
        case .wakeUp: return "sun.and.horizon.fill"
        }
    }

    /// Color de acento para el área
    var color: Color {
        switch self {
        case .hips: return Color(hex: "#FF6B6B")
        case .lowerBack: return Color(hex: "#4ECDC4")
        case .neck: return Color(hex: "#45B7D1")
        case .shoulders: return Color(hex: "#96CEB4")
        case .splits: return Color(hex: "#FFEAA7")
        case .hamstrings: return Color(hex: "#DDA0DD")
        case .wakeUp: return Color(hex: "#FF8C42")
        }
    }

    /// Descripción del área
    var areaDescription: String {
        switch self {
        case .hips: return "Open and release tight hip flexors"
        case .lowerBack: return "Relieve tension in the lower back"
        case .neck: return "Release neck and upper trap tension"
        case .shoulders: return "Loosen tight shoulders and chest"
        case .splits: return "Progress toward full splits"
        case .hamstrings: return "Lengthen tight hamstrings"
        case .wakeUp: return "Energize your body for the day"
        }
    }
}
