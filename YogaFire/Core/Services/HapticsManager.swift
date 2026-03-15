/*
 HapticsManager.swift
 Gestión centralizada de retroalimentación háptica para Yoga Fire.
 Atajos semánticos para los flujos principales de la app.
*/

import UIKit

// MARK: - HapticsManager

/// Gestión centralizada de retroalimentación háptica.
struct HapticsManager {

    private init() {}

    // MARK: - Impacto

    /// Háptico de impacto con la intensidad especificada.
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Háptico de notificación para comunicar resultados de acciones.
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }

    /// Háptico de selección para cambios de valor.
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    // MARK: - Atajos Semánticos para Yoga Fire

    /// Al tocar un botón principal (START, DONE).
    static func buttonTap() { impact(.medium) }

    /// Al completar un ejercicio individual.
    static func exerciseComplete() { notification(.success) }

    /// Al completar una rutina completa (celebración).
    static func routineComplete() { notification(.success) }

    /// Al cambiar de tab en la navegación.
    static func tabChanged() { impact(.soft) }

    /// Al marcar/desmarcar favorito.
    static func favoriteToggled() { impact(.light) }

    /// Al navegar entre ejercicios en el timer.
    static func exerciseNavigation() { impact(.rigid) }

    /// Al pausar/reanudar el timer.
    static func timerToggle() { impact(.medium) }

    /// Al seleccionar una meta de streak.
    static func goalSelected() { impact(.medium) }
}
