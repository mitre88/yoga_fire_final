/*
 Color+Extensions.swift
 Extensiones de Color para la paleta de diseño de Yoga Fire.
 Soporta inicialización desde hex y colores semánticos del sistema de diseño.
*/

import SwiftUI

// MARK: - Color desde Hex

extension Color {

    /// Inicializa un Color desde un string hexadecimal (#RRGGBB o #RRGGBBAA).
    /// - Parameter hex: String hex como "#FF6B6B" o "FF6B6B"
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let r, g, b, a: Double
        switch cleaned.count {
        case 6:
            r = Double((value >> 16) & 0xFF) / 255.0
            g = Double((value >> 8) & 0xFF) / 255.0
            b = Double(value & 0xFF) / 255.0
            a = 1.0
        case 8:
            r = Double((value >> 24) & 0xFF) / 255.0
            g = Double((value >> 16) & 0xFF) / 255.0
            b = Double((value >> 8) & 0xFF) / 255.0
            a = Double(value & 0xFF) / 255.0
        default:
            r = 0; g = 0; b = 0; a = 1
        }

        self.init(red: r, green: g, blue: b, opacity: a)
    }
}

// MARK: - Paleta Yoga Fire

extension Color {

    // Fondos
    static let yogaBackground = Color(red: 0, green: 0, blue: 0)
    static let yogaCardBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let yogaElevated = Color(red: 0.17, green: 0.17, blue: 0.18)

    // Acento principal - azul iOS
    static let yogaAccent = Color(hex: "#007AFF")

    // Colores de área del cuerpo
    static let yogaHips = Color(hex: "#FF6B6B")
    static let yogaLowerBack = Color(hex: "#4ECDC4")
    static let yogaNeck = Color(hex: "#45B7D1")
    static let yogaShoulders = Color(hex: "#96CEB4")
    static let yogaSplits = Color(hex: "#FFEAA7")
    static let yogaHamstrings = Color(hex: "#DDA0DD")
    static let yogaWakeUp = Color(hex: "#FF8C42")

    // Textos
    static let yogaTextPrimary = Color.white
    static let yogaTextSecondary = Color(white: 0.6)
    static let yogaTextTertiary = Color(white: 0.4)

    // Estados
    static let yogaSuccess = Color(hex: "#34C759")
    static let yogaWarning = Color(hex: "#FF9500")
    static let yogaDanger = Color(hex: "#FF3B30")
}
